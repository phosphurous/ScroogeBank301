use std::{env};

use actix_cors::Cors;
use actix_web::{ get, App, HttpResponse, HttpServer, Responder, http::header };



mod config;
mod routes;
mod models;
mod services;
mod error;

#[get("/api/users/health")]
async fn health() -> impl Responder {
    HttpResponse::Ok().body("healthy")
}



#[actix_web::main]
async fn main() -> std::io::Result<()> {
    config::init::init_env();

    HttpServer::new(|| {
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
            .wrap(cors)
            .service(health)
            .configure(config::init::init_services)
    })
    .bind(("0.0.0.0", 8080))?
    .run()
    .await
}