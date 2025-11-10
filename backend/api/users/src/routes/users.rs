
use actix_web::{dev::{ServiceFactory, ServiceRequest, ServiceResponse}, get, post, web, HttpMessage, HttpRequest, HttpResponse, Responder };
use paginator_actix::{PaginationQuery, PaginatedJson};

use crate::{
    config::init::AppConfigWithAwsClients, error::ServiceError, models::{
        response::ResponseBody, user::{DisableForm, PasswordResetForm, SignUpForm}
    }, 
    services::{
        user_service::{self, get_token}, 
        user_utils::{UserRole, get_user_info, get_user_roles}
    }, 
    utils::{ 
        authorisation::authorisation_check, 
        middlewares::authentication::{
            AuthMiddleware, Claims, Jwks
        }
    }
};
use serde_json::json;




pub fn admin_scope(jwks: Jwks, client_id: String, issuer: String) -> actix_web::Scope<impl ServiceFactory<ServiceRequest, Config = (), Response = ServiceResponse, Error = actix_web::Error, InitError = ()>>  {
    // TODO AUTH MIDDLEWARE ONLY ALLOWED BY SUPERUSER / ADMIN
    web::scope("/admin")
        .wrap(AuthMiddleware::new(jwks, client_id, issuer))
        .service(create_user)
        .service(disable_user)
        .service(get_users)
        // .service(update_user)
}

pub fn unauthenticated_scope() -> actix_web::Scope {
    web::scope("/unauthenticated")
        // .service(reset_password)
        // .service(authenticate)
        .service(login)
        .service(logout)
        .service(login_callback)
        .service(reset_password)
}

pub fn authenticated_scope(jwks: Jwks, client_id: String, issuer: String) -> actix_web::Scope<impl ServiceFactory<ServiceRequest, Config = (), Response = ServiceResponse, Error = actix_web::Error, InitError = ()>>  {
    web::scope("/authenticated")
        // .service(reset_password)
        .wrap(AuthMiddleware::new(jwks.clone(), client_id, issuer))
        .service(authenticate)
}


#[post("/create")]
async fn create_user(
    req: HttpRequest,
    signup_form: Result<web::Json<SignUpForm>, actix_web::Error>,
    config: web::Data<AppConfigWithAwsClients>
) -> Result<HttpResponse, ServiceError> {
    // AUTHORIZATION CHECKS
    let extensions = req.extensions();
    let claims = extensions.get::<Claims>().ok_or_else(|| {
        ServiceError::Unauthorized { error_message: "Missing auth claims".to_string() }
    })?;
    let username = &claims.username;
    let user_roles = get_user_roles(&config.aws_cognito_client, &config.aws_cognito_user_pool_id, username).await.map_err(|e| {
        ServiceError::BadRequest {
            error_message: format!("{}", e),
        }
    })?;

    let signup_form = signup_form.map_err(|err| {
        ServiceError::BadRequest {
            error_message: format!("Invalid or missing input: {}", err),
        }
    })?;

    authorisation_check(&signup_form.role, &user_roles)?;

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

#[get("/logout")]
async fn logout(
    config: web::Data<AppConfigWithAwsClients>,
) -> Result<HttpResponse, ServiceError> {
    match user_service::logout(&config.into_inner()) {
        Ok(logout_url) => return Ok(HttpResponse::Ok().json(ResponseBody::new("logged out", json!({"logout_url": logout_url})))),
        Err(err) => return Err(ServiceError::InternalServerError { error_message: err.to_string() })
    };
}

#[get("/auth/callback")]
async fn login_callback(
    query: web::Query<std::collections::HashMap<String, String>>,
    config: web::Data<AppConfigWithAwsClients>,
) -> Result<HttpResponse, ServiceError> {
    if let Some(code) = query.get("code") {
        let token = get_token(&config.into_inner(), code)
        .await
        .map_err(|e| {
            ServiceError::Unauthorized { error_message: e.to_string() }
        })?;
        Ok(HttpResponse::Ok().json(ResponseBody::new("auth token", token)))
    }else {
        Err(ServiceError::BadRequest { error_message: "Missing Code".to_string() })
    }
}

#[post("/disable")]
async fn disable_user(
    req: HttpRequest,
    disable_form: Result<web::Json<DisableForm>, actix_web::Error>,
    config: web::Data<AppConfigWithAwsClients>
) -> Result<HttpResponse, ServiceError> {
    // get requester role
    let extensions = req.extensions();
    let claims = extensions.get::<Claims>().ok_or_else(|| {
        ServiceError::Unauthorized { error_message: "Missing auth claims".to_string() }
    })?;
    let username = &claims.username;
    let user_roles = get_user_roles(&config.aws_cognito_client, &config.aws_cognito_user_pool_id, username).await.map_err(|e| {
        ServiceError::BadRequest {
            error_message: format!("{}", e),
        }
    })?;

    // get to modify
    let disable_form = disable_form.map_err(|err| {
        ServiceError::BadRequest {
            error_message: format!("Invalid or missing input: {}", err),
        }
    })?;
    let role_to_modify = get_user_roles(&config.aws_cognito_client, &config.aws_cognito_user_pool_id, &disable_form.username).await.map_err(|e| {
        ServiceError::BadRequest {
            error_message: format!("{}", e),
        }
    })?;

    authorisation_check(&role_to_modify[0], &user_roles)?;


    match user_service::change_user_status(&disable_form, &config).await {
        Ok(user) => Ok(HttpResponse::Ok().json(ResponseBody::new("user status modified", user))),
        Err(message) => Err(ServiceError::BadRequest { error_message: (message) }),
    }
}


// query params: ?page=1&per_page=10
#[get("/usergroup/{role}")]
async fn get_users(
    req: HttpRequest,
    path: web::Path<UserRole>,
    query: web::Query<PaginationQuery>,
    config: web::Data<AppConfigWithAwsClients>,
) -> Result<HttpResponse, ServiceError> {
    let extensions = req.extensions();
    let pagination_params = query.as_params();
    let role = path.into_inner();
    // log::debug!("role {}", role);


    let claims = extensions.get::<Claims>().ok_or_else(|| {
        ServiceError::Unauthorized { error_message: "Missing auth claims".to_string() }
    })?;
    let username = &claims.username;
    let user_roles = get_user_roles(&config.aws_cognito_client, &config.aws_cognito_user_pool_id, username).await.map_err(|e| {
        ServiceError::BadRequest {
            error_message: format!("{}", e),
        }
    })?;
    authorisation_check(&role, &user_roles)?;

    let start = pagination_params.offset() as usize;
    let page_size = pagination_params.per_page as usize;
    log::debug!("page_size {}", page_size);

    match user_service::get_users(&config, &role).await {
        Ok(all_users) => {
            
            // Apply manual slicing using pagination data
            let length = all_users.len();
            let end = std::cmp::min(start + page_size, length);
            let paginated_json = PaginatedJson::new(all_users[start..end].to_vec(), &pagination_params, length as u32);
            let res = paginated_json.respond_to(&req);
            Ok(res)
        },
        Err(message) => Err(ServiceError::BadRequest { error_message: (message) }),
    }
}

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


#[get("")]
async fn authenticate(
    req: HttpRequest,
    config: web::Data<AppConfigWithAwsClients>
) -> Result<HttpResponse, ServiceError> {
    let extensions = req.extensions();
    let claims = extensions.get::<Claims>().ok_or_else(|| {
        ServiceError::Unauthorized { error_message: "Missing auth claims".to_string() }
    })?;
    let username = &claims.username;
    
    match get_user_info(&config.aws_cognito_client, &config.aws_cognito_user_pool_id, &username).await {
        Ok(user) => Ok(HttpResponse::Ok().json(ResponseBody::new("authenticated", user))),
        Err(message) => Err(ServiceError::BadRequest { error_message: format!("{}", message) })  
    }
}

// #[post("/reset")]
// async fn reset_password(
//     config: web::Data<AppConfigWithAwsClients>,
//     password_reset_form: Result<web::Json<PasswordResetForm>, actix_web::Error>,

// ) -> Result<HttpResponse, ServiceError> {
    
//     let password_reset_form = password_reset_form.map_err(|err| {
//         ServiceError::BadRequest {
//             error_message: format!("Invalid or missing input: {}", err),
//         }
//     })?;
//     let username = password_reset_form.into_inner().email;

//     match user_service::reset_password(&config, username).await {
//         Ok(code_delivery_details) => Ok(HttpResponse::Ok().json(ResponseBody::new("triggered password reset", code_delivery_details))),
//         Err(message) => Err(ServiceError::InternalServerError { error_message: (message) }),
//     }
// }
#[post("/reset")]
async fn reset_password(
    config: web::Data<AppConfigWithAwsClients>,
    password_reset_form: Result<web::Json<PasswordResetForm>, actix_web::Error>,

) -> Result<HttpResponse, ServiceError> {
    
    let password_reset_form = password_reset_form.map_err(|err| {
        ServiceError::BadRequest {
            error_message: format!("Invalid or missing input: {}", err),
        }
    })?;
    let username = password_reset_form.into_inner().email;

    match user_service::reset_password(&config, username).await {
        Ok(_) => Ok(HttpResponse::Ok().json(ResponseBody::new("triggered password reset", {}))),
        Err(message) => Err(ServiceError::InternalServerError { error_message: (message) }),
    }
}

