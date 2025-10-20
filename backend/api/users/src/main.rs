use actix_cors::Cors;
use actix_web::{ web, get, App, HttpResponse, HttpServer, Responder, http::header, middleware::Logger };

use crate::{
    config::init::AppConfigWithAwsClients, utils::middlewares::authentication::fetch_jwks, 
};


mod config;
mod routes;
mod models;
mod services;
mod error;
mod utils;

#[get("/api/users/health")]
async fn health() -> impl Responder {
    HttpResponse::Ok().body("healthy")
}



#[actix_web::main]
async fn main() -> std::io::Result<()> {
    let app_config = config::init::init_env();
    let updated_app_config: AppConfigWithAwsClients = config::init::inject_aws_clients(app_config).await.expect("Failed to initialize OAuth client");
    let shared_app_config = web::Data::new(updated_app_config.clone());
    
    // http://localhost:4566/ap-southeast-1_cc3dfb8834a34bb8bf6c20f3d01aa30d/.well-known/jwks.json
    let jwks = fetch_jwks(&updated_app_config).await.unwrap();
    let issuer = format!("{}/{}", &updated_app_config.cognito_endpoint, &updated_app_config.aws_cognito_user_pool_id);

    env_logger::init();

    HttpServer::new(move || {
        let cors = Cors::default()
        // dev
            .allowed_origin("http://localhost:5173")
        //prod
            .allowed_origin("http://localhost:3000")
            .allow_any_method()
            .allow_any_header()
            // .allowed_headers(vec![header::AUTHORIZATION, header::ACCEPT])
            // .allowed_header(header::CONTENT_TYPE)
            .supports_credentials() // allow cookies / auth headers if needed
            .max_age(3600);

        
        App::new()
            .wrap(cors)
            .wrap(Logger::default())
            .app_data(shared_app_config.clone())
            .service(health)
            .configure(|cfg| {config::init::init_services(cfg, jwks.clone(), updated_app_config.aws_cognito_user_pool_client_id.clone(), issuer.clone())})
    })
    .bind(("0.0.0.0", 8080))?
    .run()
    .await
}