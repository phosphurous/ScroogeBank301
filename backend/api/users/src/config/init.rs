use std::env;
use dotenv::dotenv;
use actix_web::web;

use crate::{routes};
use aws_sdk_cognitoidentityprovider;
use derive_more::Deref;
use oauth2::{
    basic::{BasicClient, BasicErrorResponseType, BasicTokenType}, 
    AuthUrl, ClientId, EmptyExtraTokenFields, EndpointNotSet, EndpointSet, 
    RedirectUrl, RevocationErrorResponseType, StandardErrorResponse, StandardRevocableToken, 
    StandardTokenIntrospectionResponse, StandardTokenResponse, TokenUrl
};
pub struct AppConfig {
    pub deploy_env: String,
    pub cognito_endpoint: String,
    pub self_domain: String,
    pub aws_region: String,
    pub aws_cognito_user_pool_client_id: String,
    pub aws_cognito_user_pool_id: String,
    pub aws_cognito_superadmin_group_name: String,
    pub aws_cognito_admin_group_name: String,
    pub aws_cognito_agent_group_name: String
}

#[derive(Deref)]
pub struct AppConfigWithAwsClients {
    pub aws_cognito_client: aws_sdk_cognitoidentityprovider::Client,
    pub aws_oauth_client: oauth2::Client<StandardErrorResponse<BasicErrorResponseType>, StandardTokenResponse<EmptyExtraTokenFields, BasicTokenType>, StandardTokenIntrospectionResponse<EmptyExtraTokenFields, BasicTokenType>, StandardRevocableToken, StandardErrorResponse<RevocationErrorResponseType>, EndpointSet, EndpointNotSet, EndpointNotSet, EndpointNotSet, EndpointSet>,
    #[deref]
    pub config:AppConfig
}

pub fn init_env() -> AppConfig{
    dotenv().ok();
    let deploy_env = env::var("DEPLOY_ENV").expect("DEPLOY_ENV not found");
    
    let cognito_endpoint: String = match deploy_env.as_str() {
        "local" => env::var("LOCALSTACK_COGNITO_ENDPOINT").expect("LOCALSTACK_COGNITO_ENDPOINT not found"),
        "production" => env::var("PRODUCTION_COGNITO_ENDPOINT").expect("PRODUCTION_COGNITO_ENDPOINT not found"),
        other => panic!("Unsupported DEPLOY_ENV value: {}", other),
    };
    let self_domain: String = match deploy_env.as_str() {
        "local" => env::var("LOCALSTACK_SELF_DOMAIN").expect("LOCALSTACK_SELF_DOMAIN not found"),
        "production" => env::var("PRODUCTION_SELF_DOMAIN").expect("PRODUCTION_SELF_DOMAIN not found"),
        other => panic!("Unsupported DEPLOY_ENV value: {}", other),
    };
     
    let aws_region = env::var("AWS_REGION").expect("AWS_REGION not found");
    let aws_cognito_user_pool_client_id = env::var("AWS_COGNITO_USER_POOL_CLIENT_ID").expect("AWS_COGNITO_USER_POOL_CLIENT_ID not found");
    let aws_cognito_user_pool_id = env::var("AWS_COGNITO_USER_POOL_ID").expect("AWS_COGNITO_USER_POOL_ID not found");
    let aws_cognito_superadmin_group_name = env::var("AWS_COGNITO_SUPERADMIN_GROUP_NAME").expect("AWS_COGNITO_SUPERADMIN_GROUP_NAME not found");
    let aws_cognito_admin_group_name = env::var("AWS_COGNITO_ADMIN_GROUP_NAME").expect("AWS_COGNITO_ADMIN_GROUP_NAME not found");
    let aws_cognito_agent_group_name = env::var("AWS_COGNITO_AGENT_GROUP_NAME").expect("AWS_COGNITO_AGENT_GROUP_NAME not found");

    AppConfig{
        deploy_env,
        cognito_endpoint,
        self_domain,
        aws_region,
        aws_cognito_user_pool_client_id,
        aws_cognito_user_pool_id,
        aws_cognito_superadmin_group_name,
        aws_cognito_admin_group_name,
        aws_cognito_agent_group_name
    }
}

pub async fn inject_aws_clients(app_config:AppConfig) -> Result<AppConfigWithAwsClients, String> {
    // TODO: GET COGNITO CLIENT HERE AND PASS IT DOWN
    let cognito_client = crate::utils::aws::init::get_cognito_client(&app_config).await;
    let oauth_client = init_auth_client(&app_config).map_err(|e| e.to_string())?;
    Ok(AppConfigWithAwsClients { aws_cognito_client: cognito_client, config: app_config , aws_oauth_client: oauth_client})
}

pub fn init_services(cfg: &mut web::ServiceConfig) {
    cfg.service(
        web::scope("/api/users")
            .service(routes::users::admin_scope())
            .service(routes::users::unauthenticated_scope())
    );
}


pub fn init_auth_client(app_config: &AppConfig) -> Result<oauth2::Client<StandardErrorResponse<BasicErrorResponseType>, StandardTokenResponse<EmptyExtraTokenFields, BasicTokenType>, StandardTokenIntrospectionResponse<EmptyExtraTokenFields, BasicTokenType>, StandardRevocableToken, StandardErrorResponse<RevocationErrorResponseType>, EndpointSet, EndpointNotSet, EndpointNotSet, EndpointNotSet, EndpointSet>, std::string::String> {
    let auth_url = AuthUrl::new(format!(
            "{}/_aws/cognito-idp/login", app_config.cognito_endpoint
    )
    ).map_err(|e| e.to_string())?;

    let token_url = TokenUrl::new(format!(
            "{}/_aws/cognito-idp/oauth2/token", app_config.cognito_endpoint
        )
    ).map_err(|e| e.to_string())?;

    let redirect_url = RedirectUrl::new(
        format!("{}/api/users/unauthenticated/auth/callback", app_config.self_domain)
    ).map_err(|e| e.to_string())?;

    let client = BasicClient::new(ClientId::new(app_config.aws_cognito_user_pool_client_id.to_string()))
        .set_auth_uri(auth_url)
        .set_token_uri(token_url)
        .set_redirect_uri(redirect_url);

    Ok(client)
    
}

