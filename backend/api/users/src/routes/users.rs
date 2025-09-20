use actix_web::{post, web, HttpResponse };
use crate::{
    error::ServiceError,
    models::{
        response::ResponseBody, user::SignUpForm
    },
    services::user_service,
};


pub fn admin_scope() -> actix_web::Scope {
    web::scope("/admin")
        .service(create_user)
        .service(disable_user)
        .service(update_user)
}

pub fn unauthenticated_scope() -> actix_web::Scope {
    web::scope("/unauthenticated")
        .service(reset_password)
        .service(authenticate)
}

#[post("/create")]
async fn create_user(
    signup_form: Result<web::Json<SignUpForm>, actix_web::Error>
) -> Result<HttpResponse, ServiceError> {
    let signup_form = signup_form.map_err(|err| {
        ServiceError::BadRequest {
            error_message: format!("Invalid or missing input: {}", err),
        }
    })?;
    match user_service::create_user(signup_form.into_inner()) {
        Ok(user) => Ok(HttpResponse::Ok().json(ResponseBody::new("user created", user))),
        Err(message) => Err(ServiceError::BadRequest { error_message: (message) }),
    }
}
#[post("/disable")]
async fn disable_user(
    signup_form: Result<web::Json<SignUpForm>, actix_web::Error>
) -> Result<HttpResponse, ServiceError> {
    let signup_form = signup_form.map_err(|err| {
        ServiceError::BadRequest {
            error_message: format!("Invalid or missing input: {}", err),
        }
    })?;
    match user_service::create_user(signup_form.into_inner()) {
        Ok(user) => Ok(HttpResponse::Ok().json(ResponseBody::new("user created", user))),
        Err(message) => Err(ServiceError::BadRequest { error_message: (message) }),
    }
}

#[post("/update")]
async fn update_user(
    signup_form: Result<web::Json<SignUpForm>, actix_web::Error>
) -> Result<HttpResponse, ServiceError> {
    let signup_form = signup_form.map_err(|err| {
        ServiceError::BadRequest {
            error_message: format!("Invalid or missing input: {}", err),
        }
    })?;
    match user_service::create_user(signup_form.into_inner()) {
        Ok(user) => Ok(HttpResponse::Ok().json(ResponseBody::new("user created", user))),
        Err(message) => Err(ServiceError::BadRequest { error_message: (message) }),
    }
}

#[post("/authenticate")]
async fn authenticate(
    signup_form: Result<web::Json<SignUpForm>, actix_web::Error>
) -> Result<HttpResponse, ServiceError> {
    let signup_form = signup_form.map_err(|err| {
        ServiceError::BadRequest {
            error_message: format!("Invalid or missing input: {}", err),
        }
    })?;
    match user_service::create_user(signup_form.into_inner()) {
        Ok(user) => Ok(HttpResponse::Ok().json(ResponseBody::new("user created", user))),
        Err(message) => Err(ServiceError::BadRequest { error_message: (message) }),
    }
}

#[post("/reset")]
async fn reset_password(
    signup_form: Result<web::Json<SignUpForm>, actix_web::Error>
) -> Result<HttpResponse, ServiceError> {
    let signup_form = signup_form.map_err(|err| {
        ServiceError::BadRequest {
            error_message: format!("Invalid or missing input: {}", err),
        }
    })?;
    match user_service::create_user(signup_form.into_inner()) {
        Ok(user) => Ok(HttpResponse::Ok().json(ResponseBody::new("user created", user))),
        Err(message) => Err(ServiceError::BadRequest { error_message: (message) }),
    }
}