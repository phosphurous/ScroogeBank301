use actix_web::{dev::{ServiceFactory, ServiceRequest, ServiceResponse}, get, post, web, HttpResponse };
use crate::{
    config::init::AppConfigWithAwsClients, error::ServiceError, models::{
        response::ResponseBody, user::{LoginForm, SignUpForm, UserConfig}
    }, services::user_service::{self, authenticate_with_mfa, get_token}, utils::middlewares::authentication::{AuthMiddleware, Jwks}
    
};
use serde_json::json;




pub fn admin_scope(jwks: Jwks, client_id: String, issuer: String) -> actix_web::Scope<impl ServiceFactory<ServiceRequest, Config = (), Response = ServiceResponse, Error = actix_web::Error, InitError = ()>>  {
    // TODO AUTH MIDDLEWARE ONLY ALLOWED BY SUPERUSER / ADMIN
    web::scope("/admin")
        .wrap(AuthMiddleware::new(jwks.clone(), client_id, issuer))
        .service(create_user)
        // .service(disable_user)
        // .service(update_user)
}

pub fn unauthenticated_scope() -> actix_web::Scope {
    web::scope("/unauthenticated")
        // .service(reset_password)
        .service(authenticate)
        .service(login)
        .service(login_callback)
}


#[post("/create")]
async fn create_user(
    signup_form: Result<web::Json<SignUpForm>, actix_web::Error>,
    config: web::Data<AppConfigWithAwsClients>
) -> Result<HttpResponse, ServiceError> {

    let signup_form = signup_form.map_err(|err| {
        ServiceError::BadRequest {
            error_message: format!("Invalid or missing input: {}", err),
        }
    })?;
    let user = user_service::create_user(
        signup_form.into_inner(),
        &config,
    ).await.map_err(|message| ServiceError::BadRequest { error_message: message })?;

    Ok(HttpResponse::Ok().json(ResponseBody::new("user created", user)))
}

#[get("/login")]
async fn login(
    config: web::Data<AppConfigWithAwsClients>
) -> Result<HttpResponse, ServiceError>  {

    let auth_url = user_service::login(&config.into_inner()).await
        .map_err(|e| {
            ServiceError::InternalServerError { error_message: e.to_string() }
        })?;
    Ok(HttpResponse::Ok().json(ResponseBody::new("redirect to oauth", json!({"auth_url": auth_url}))))
}

#[get("/auth/callback")]
async fn login_callback(
    query: web::Query<std::collections::HashMap<String, String>>,
    config: web::Data<AppConfigWithAwsClients>
) -> Result<HttpResponse, ServiceError> {
    if let Some(code) = query.get("code") {
        let token = get_token(&config.into_inner(), code).await
        .map_err(|e| {
            ServiceError::InternalServerError { error_message: e.to_string() }
        })?;
        Ok(HttpResponse::Ok().json(ResponseBody::new("auth token", token)))
    }else {
        Err(ServiceError::BadRequest { error_message: "Missing Code".to_string() })
    }
}
// #[post("/disable")]
// async fn disable_user(
//     user_config: Result<web::Json<UserConfig>, actix_web::Error>
// ) -> Result<HttpResponse, ServiceError> {

//     let user_config = user_config.map_err(|err| {
//         ServiceError::BadRequest {
//             error_message: format!("Invalid or missing input: {}", err),
//         }
//     })?;
//     match user_service::disable_user(user_config.into_inner()) {
//         Ok(user) => Ok(HttpResponse::Ok().json(ResponseBody::new("user disabled", {}))),
//         Err(message) => Err(ServiceError::BadRequest { error_message: (message) }),
//     }
// }

// #[post("/update")]
// async fn update_user(
//     signup_form: Result<web::Json<SignUpForm>, actix_web::Error>
// ) -> Result<HttpResponse, ServiceError> {
//     let signup_form = signup_form.map_err(|err| {
//         ServiceError::BadRequest {
//             error_message: format!("Invalid or missing input: {}", err),
//         }
//     })?;
    
// }

#[post("/authenticate")]
async fn authenticate(
    login_form: Result<web::Json<LoginForm>, actix_web::Error>,
    config: web::Data<AppConfigWithAwsClients>
) -> Result<HttpResponse, ServiceError> {
    let login_form = login_form.map_err(|err| {
        ServiceError::BadRequest {
            error_message: format!("Invalid or missing input: {}", err),
        }
    })?;
    
    let auth = authenticate_with_mfa(&config.aws_cognito_client.clone(), &login_form.client_id, &login_form.username, &login_form.password, login_form.mfa_code.clone())
    .await.map_err(|message| ServiceError::BadRequest { error_message: message })?;

    Ok(HttpResponse::Ok().json(ResponseBody::new("authentication", auth)))
}

// #[post("/reset")]
// async fn reset_password(
//     signup_form: Result<web::Json<SignUpForm>, actix_web::Error>
// ) -> Result<HttpResponse, ServiceError> {
//     let signup_form = signup_form.map_err(|err| {
//         ServiceError::BadRequest {
//             error_message: format!("Invalid or missing input: {}", err),
//         }
//     })?;
    
// }