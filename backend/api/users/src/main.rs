use actix_cors::Cors;
use actix_web::{ web, get, App, HttpResponse, HttpServer, Responder, http::header, middleware::Logger };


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
    let updated_app_config: config::init::AppConfigWithAwsClients = config::init::inject_aws_clients(app_config).await.expect("Failed to initialize OAuth client");
    let shared_app_config = web::Data::new(updated_app_config);
    env_logger::init();

    HttpServer::new(move || {
        let cors = Cors::default()
        // dev
            .allowed_origin("http://localhost:5173")
        //prod
            .allowed_origin("http://localhost:3000")
            .allowed_methods(vec!["GET", "POST"])
            .allowed_headers(vec![header::AUTHORIZATION, header::ACCEPT])
            .allowed_header(header::CONTENT_TYPE)
            .max_age(3600);

        
        App::new()
            .wrap(Logger::default())
            .wrap(cors)
            .app_data(shared_app_config.clone())
            .service(health)
            .configure(config::init::init_services)
    })
    .bind(("0.0.0.0", 8080))?
    .run()
    .await
}