use std::env;
use dotenv::dotenv;
use actix_web::web;

use crate::routes;
use aws_sdk_cognitoidentityprovider;
use derive_more::Deref;

pub struct AppConfig {
    pub deploy_env: String,
    pub cognito_endpoint: String,
    pub aws_cognito_user_pool_id: String,
    pub aws_cognito_admin_group_name: String,
    pub aws_cognito_agent_group_name: String
}

#[derive(Deref)]
pub struct AppConfigWithAwsClients {
    pub aws_cognito_client: aws_sdk_cognitoidentityprovider::Client,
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
    let aws_cognito_user_pool_id = env::var("AWS_COGNITO_USER_POOL_ID").expect("AWS_COGNITO_USER_POOL_ID not found");
    let aws_cognito_admin_group_name = env::var("AWS_COGNITO_ADMIN_GROUP_NAME").expect("AWS_COGNITO_ADMIN_GROUP_NAME not found");
    let aws_cognito_agent_group_name = env::var("AWS_COGNITO_AGENT_GROUP_NAME").expect("AWS_COGNITO_AGENT_GROUP_NAME not found");

    AppConfig{
        deploy_env,
        cognito_endpoint,
        aws_cognito_user_pool_id,
        aws_cognito_admin_group_name,
        aws_cognito_agent_group_name
    }
}

pub async fn inject_aws_clients(app_config:AppConfig) -> AppConfigWithAwsClients {
    // TODO: GET COGNITO CLIENT HERE AND PASS IT DOWN
    let cognito_client = crate::utils::aws::init::get_cognito_client(&app_config).await;
    AppConfigWithAwsClients { aws_cognito_client: cognito_client, config: app_config }
}

pub fn init_services(cfg: &mut web::ServiceConfig) {
    cfg.service(
        web::scope("/api/users")
            .service(routes::users::admin_scope())
            .service(routes::users::unauthenticated_scope())
    );
}