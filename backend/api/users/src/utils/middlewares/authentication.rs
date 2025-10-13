use actix_web::{dev::{forward_ready, Service, ServiceRequest, ServiceResponse, Transform}, web::head, Error, HttpMessage, HttpResponse};
use futures_util::future::{ok, Ready, LocalBoxFuture};
use serde::Deserialize;
use std::{future::ready, rc::Rc, sync::Arc};
use jsonwebtoken::{decode, decode_header, jwk::Jwk, Algorithm, DecodingKey, Validation};

use crate::config::init::AppConfigWithAwsClients;

#[derive(Debug, Deserialize)]
pub struct Claims {
  exp: usize,
  iss: String,
  sub: String,
  auth_time: usize,
  iat: usize,
  event_id: String,
  token_use: String,
  jti: String,
  pub username: String,
  client_id: String,
  scope: String,
  #[serde(rename = "cognito:groups")]
  groups: Option<Vec<String>>,
}

// JWK Set type
#[derive(Clone, Debug, Deserialize)]
pub struct Jwks {
    keys: Vec<jsonwebtoken::jwk::Jwk>,
}
pub struct AuthMiddleware {
    jwks: Rc<Jwks>,
    audience: String,
    issuer: String
}

impl AuthMiddleware {
    pub fn new (jwks: Jwks, audience:String, issuer:String) -> Self {
        Self {
            jwks: Rc::new(jwks),
            audience,
            issuer,
        }
    }
}


impl<S, B> Transform<S, ServiceRequest> for AuthMiddleware 
where
    S: Service<ServiceRequest, Response = ServiceResponse<B>, Error = Error> + 'static,
    B: 'static,
{
    type Response = ServiceResponse<B>;
    type Error = Error;
    type Transform = AuthMiddlewareImpl<S>;
    type InitError = ();
    type Future = Ready<Result<Self::Transform, Self::InitError>>;

    fn new_transform(&self, service: S) -> Self::Future {
        ok(AuthMiddlewareImpl{
            service: Arc::new(service),
            jwks: self.jwks.clone(),
            audience: self.audience.clone(),
            issuer: self.issuer.clone()
        })
    }

}

pub struct AuthMiddlewareImpl<S> {
    service: Arc<S>,
    jwks: Rc<Jwks>,
    audience: String,
    issuer: String,
}

impl<S,B> Service<ServiceRequest> for AuthMiddlewareImpl<S> 
where 
    S: Service<ServiceRequest, Response = ServiceResponse<B>, Error = Error> + 'static,
    B: 'static,
{
    type Response = ServiceResponse<B>;
    type Error = Error;
    type Future = LocalBoxFuture<'static, Result<Self::Response, Self::Error>>;

    forward_ready!(service);

    fn call(&self, req: ServiceRequest) -> Self::Future {
        let jwks = self.jwks.clone();
        let audience = self.audience.clone();
        let issuer = self.issuer.clone();
        let srv = self.service.clone();

        
        Box::pin(async move {
            let auth_header = req.headers().get("Authorization").clone();

            if let Some(auth_value) = auth_header {
                if let Ok(auth_str) = auth_value.to_str() {
                    if let Some(token) = auth_str.strip_prefix("Bearer ") {
                        let header = decode_header(token).map_err(|_| actix_web::error::ErrorUnauthorized("Invalid header"))?;
                        let kid = header.kid.ok_or_else(|| actix_web::error::ErrorUnauthorized("No kid"))?;
                        let jwk = jwks.keys.iter().find(|k| k.common.key_id == Some(kid.clone()))
                        .ok_or_else(|| actix_web::error::ErrorUnauthorized("Unknown kid"))?;
                        let decoding_key = DecodingKey::from_jwk(jwk).map_err(|_| actix_web::error::ErrorUnauthorized("Bad JWK"))?;

                        let mut validation = Validation::new(Algorithm::RS256);
                        validation.set_audience(&[&audience]);
                        validation.set_issuer(&[&issuer]);

                        log::debug!("Audience expected: {:?}", audience);
                        log::debug!("Issuer expected: {:?}", issuer);
                        // log::debug!("Token claims: {:?}", token_data.claims);
                        let token_data = decode::<Claims>(token, &decoding_key, &validation)
                            .map_err(|e| {
                                log::error!("Token decode error: {:?}", e);

                                actix_web::error::ErrorUnauthorized("Invalid token")
                            })?;
                        req.extensions_mut().insert(token_data.claims);
                        return srv.call(req).await;
                    }
                }
            }
            Err(actix_web::error::ErrorUnauthorized("Missing bearer token"))
        })
    }
}



pub async fn fetch_jwks(app_config: &AppConfigWithAwsClients) -> Result<Jwks, String> {
    log::debug!("Audience expected: {:?}", app_config.cognito_client_endpoint);

    let url = format!("{}/{}/.well-known/jwks.json",
        app_config.cognito_client_endpoint,
        app_config.aws_cognito_user_pool_id
    );

    let resp = reqwest::get(&url)
        .await
        .map_err(|e| e.to_string())?   // network errors
        .json::<Jwks>()
        .await
        .map_err(|e| e.to_string())?;  // JSON parsing errors

    Ok(resp)
}