use std::env;
use dotenv::dotenv;
use actix_web::web;

use crate::routes;


pub fn init_env() {
    dotenv().ok();
    env::var("TEST_ENV_VAR").expect("TEST_ENV_VAR not found");
}

pub fn init_services(cfg: &mut web::ServiceConfig) {
    cfg.service(
        web::scope("/api/users")
            .service(routes::users::admin_scope())
            .service(routes::users::unauthenticated_scope())
    );
}