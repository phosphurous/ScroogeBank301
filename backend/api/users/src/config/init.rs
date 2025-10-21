use std::env;
use dotenv::dotenv;
use actix_web::web;

use crate::{routes, utils::{aws::init::init_auth_client, middlewares::authentication::Jwks}};
use aws_sdk_cognitoidentityprovider;
use derive_more::Deref;
use oauth2::{
    basic::{BasicErrorResponseType, BasicTokenType}, 
    EmptyExtraTokenFields, EndpointNotSet, EndpointSet, 
    RevocationErrorResponseType, StandardErrorResponse, StandardRevocableToken, 
    StandardTokenIntrospectionResponse, StandardTokenResponse
};
#[derive(Clone)]
pub struct AppConfig {
    pub deploy_env: String,
    pub iss_endpoint: String,
    pub token_endpoint: String,
    pub jwk_endpoint: String,
    pub login_endpoint: String,
    pub logout_endpoint: String,
    pub cognito_client_endpoint: String,
    pub fe_domain: String,

    pub aws_region: String,
    pub aws_cognito_user_pool_client_id: String,
    pub aws_cognito_user_pool_id: String,
    pub aws_cognito_superadmin_group_name: String,
    pub aws_cognito_admin_group_name: String,
    pub aws_cognito_agent_group_name: String
}

#[derive(Deref, Clone)]
pub struct AppConfigWithAwsClients {
    pub aws_cognito_client: aws_sdk_cognitoidentityprovider::Client,
    pub aws_oauth_client: oauth2::Client<StandardErrorResponse<BasicErrorResponseType>, StandardTokenResponse<EmptyExtraTokenFields, BasicTokenType>, StandardTokenIntrospectionResponse<EmptyExtraTokenFields, BasicTokenType>, StandardRevocableToken, StandardErrorResponse<RevocationErrorResponseType>, EndpointSet, EndpointNotSet, EndpointNotSet, EndpointNotSet, EndpointSet>,
    #[deref]
    pub config:AppConfig
}

pub fn init_env() -> AppConfig{
    dotenv().ok();
    let deploy_env = env::var("DEPLOY_ENV").expect("DEPLOY_ENV not found");

    // who issues the token either AWS or localstack
    let iss_endpoint: String = match deploy_env.as_str() {
        "local" => env::var("LOCALSTACK_ISS_ENDPOINT").expect("LOCALSTACK_ISS_ENDPOINT not found"),
        "production" => env::var("PRODUCTION_ISS_ENDPOINT").expect("PRODUCTION_ISS_ENDPOINT not found"),
        other => panic!("Unsupported DEPLOY_ENV value: {}", other),
    };

    // endpoint user redirected to for auth: must be resolvable
    let cognito_client_endpoint: String = match deploy_env.as_str() {
        "local" => env::var("LOCALSTACK_COGNITO_CLIENT_ENDPOINT").expect("LOCALSTACK_COGNITO_CLIENT_ENDPOINT not found"),
        "production" => env::var("PRODUCTION_COGNITO_CLIENT_ENDPOINT").expect("PRODUCTION_COGNITO_CLIENT_ENDPOINT not found"),
        other => panic!("Unsupported DEPLOY_ENV value: {}", other),
    };

    // who issues the token: so it is the client endpoint that issues the token 
    let token_endpoint: String = match deploy_env.as_str() {
        "local" => format!("{}/_aws/cognito-idp", &cognito_client_endpoint),
        "production" => cognito_client_endpoint.clone(),
        other => panic!("Unsupported DEPLOY_ENV value: {}", other),
    };

    // where we go to get whitelisted iss. docker must use service name hence using cognito_client but in prod aws issue so iss endpoint 
    let jwk_endpoint: String = match deploy_env.as_str() {
        "local" => cognito_client_endpoint.clone(),
        "production" => iss_endpoint.clone(),
        other => panic!("Unsupported DEPLOY_ENV value: {}", other),
    };

    // login should by right be client. the only reason we using cognito here is because we need resolve it in the browser
    let login_endpoint: String = match deploy_env.as_str() {
        "local" => format!("{}/_aws/cognito-idp/login", &iss_endpoint),
        "production" => format!("{}/oauth2/authorize", &cognito_client_endpoint),
        other => panic!("Unsupported DEPLOY_ENV value: {}", other),
    };

    // same for logout
    let logout_endpoint: String = match deploy_env.as_str() {
        "local" => format!("{}/_aws/cognito-idp", &iss_endpoint),
        "production" => cognito_client_endpoint.clone(),
        other => panic!("Unsupported DEPLOY_ENV value: {}", other),
    };


    let fe_domain: String = match deploy_env.as_str() {
        "local" => env::var("LOCALSTACK_FE_DOMAIN").expect("LOCALSTACK_FE_DOMAIN not found"),
        "production" => env::var("PRODUCTION_FE_DOMAIN").expect("PRODUCTION_FE_DOMAIN not found"),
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
        iss_endpoint,
        token_endpoint,
        jwk_endpoint,
        login_endpoint,
        logout_endpoint,
        cognito_client_endpoint,
        fe_domain,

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

pub fn init_services(cfg: &mut web::ServiceConfig, jwks: Jwks, client_id: String, issuer: String) {
    cfg.service(
        web::scope("/api/users")
            .service(routes::users::admin_scope(jwks.clone(), client_id.clone(), issuer.clone()))
            .service(routes::users::authenticated_scope(jwks, client_id, issuer))
            .service(routes::users::unauthenticated_scope())
    );
}


