use crate::config::init::AppConfig;
use aws_config::{
    self,
    BehaviorVersion, Region
};
use aws_sdk_cognitoidentityprovider::{
    config::endpoint::{
        Endpoint,ResolveEndpoint, EndpointFuture, Params
    },
    Client, config::Builder
};

use oauth2::{
    basic::{BasicClient, BasicErrorResponseType, BasicTokenType}, 
    AuthUrl, ClientId, EmptyExtraTokenFields, EndpointNotSet, EndpointSet, 
    RedirectUrl, RevocationErrorResponseType, StandardErrorResponse, StandardRevocableToken, 
    StandardTokenIntrospectionResponse, StandardTokenResponse, TokenUrl
};

#[derive(Debug)]
struct StageResolver { stage: String }
impl ResolveEndpoint for StageResolver {
    fn resolve_endpoint(&self, _params: &Params) -> EndpointFuture<'_> {
        let stage = &self.stage;
        EndpointFuture::ready(Ok(Endpoint::builder().url(format!("{stage}")).build()))
    }
}

pub async fn get_cognito_client(app_config:&AppConfig) -> Client {
    let shared_config = aws_config::defaults(BehaviorVersion::latest())
                                .region(Region::new(app_config.aws_region.clone()))
                                .load().await;
    
    let config = if app_config.deploy_env == "local" {
        let resolver = StageResolver { stage: app_config.cognito_client_endpoint.clone() };
        Builder::from(&shared_config)
            .endpoint_resolver(resolver)
            .build()
        }else {
            Builder::from(&shared_config).build()
        };
    Client::from_conf(config)
}


pub fn init_auth_client(app_config: &AppConfig) -> Result<oauth2::Client<StandardErrorResponse<BasicErrorResponseType>, StandardTokenResponse<EmptyExtraTokenFields, BasicTokenType>, StandardTokenIntrospectionResponse<EmptyExtraTokenFields, BasicTokenType>, StandardRevocableToken, StandardErrorResponse<RevocationErrorResponseType>, EndpointSet, EndpointNotSet, EndpointNotSet, EndpointNotSet, EndpointSet>, std::string::String> {
    // must be resolvable by browser
    let auth_url = AuthUrl::new(format!(
            "{}/_aws/cognito-idp/login", app_config.login_domain
    )
    ).map_err(|e| e.to_string())?;

    let token_url = TokenUrl::new(format!(
            "{}/_aws/cognito-idp/oauth2/token", app_config.cognito_client_endpoint
        )
    ).map_err(|e| e.to_string())?;
    log::debug!("Audience expected: {:?}", token_url);

    let redirect_url = RedirectUrl::new(
        format!("{}/auth/callback", app_config.fe_domain)
    ).map_err(|e| e.to_string())?;

    let client = BasicClient::new(ClientId::new(app_config.aws_cognito_user_pool_client_id.to_string()))
        .set_auth_uri(auth_url)
        .set_token_uri(token_url)
        .set_redirect_uri(redirect_url);

    Ok(client)
    
}
