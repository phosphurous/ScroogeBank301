use std::env;
use dotenv::dotenv;
use actix_web::web;

use crate::routes;

pub struct AppConfig {
    pub deploy_env: String,
    pub cognito_endpoint: String
}

pub fn init_env() -> AppConfig{
    dotenv().ok();
    let deploy_env = env::var("DEPLOY_ENV").expect("DEPLOY_ENV not found");
    
    let cognito_endpoint: String = match deploy_env.as_str() {
        "local" => env::var("LOCALSTACK_COGNITO_ENDPOINT").expect("LOCALSTACK_COGNITO_ENDPOINT not found"),
        "production" => env::var("PRODUCTION_COGNITO_ENDPOINT").expect("PRODUCTION_COGNITO_ENDPOINT not found"),
        other => panic!("Unsupported DEPLOY_ENV value: {}", other),
    }; 

    // TODO: GET COGNITO CLIENT HERE AND PASS IT DOWN

    AppConfig{
        deploy_env,
        cognito_endpoint
    }
}

pub fn init_services(cfg: &mut web::ServiceConfig) {
    cfg.service(
        web::scope("/api/users")
            .service(routes::users::admin_scope())
            .service(routes::users::unauthenticated_scope())
    );
}