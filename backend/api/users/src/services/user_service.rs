use std::collections::HashMap;
use aws_sdk_cognitoidentityprovider::types::{AttributeType, AuthFlowType, ChallengeNameType};
use oauth2::{
    basic::BasicTokenType, reqwest, CsrfToken, EmptyExtraTokenFields, PkceCodeChallenge, StandardTokenResponse
};

use crate::{
    config::init::AppConfigWithAwsClients, models::user::{AuthenticatedResponse, SignUpForm, User, UserConfig, UserConfigStatus, UserRole}
};

// each user only need email => uid, role => group
pub async fn create_user(sign_up_form: SignUpForm, app_config: &AppConfigWithAwsClients) -> Result<User, String>{
    let cognito_client = app_config.aws_cognito_client.clone();

    let email = sign_up_form.email.as_str();
    let role = sign_up_form.role.clone();
    let user_pool_id = app_config.aws_cognito_user_pool_id.as_str();

    // Create user attributes
    let email_attribute = AttributeType::builder().name("email").value(email).build().map_err(|e| format!("Failed to build email attribute: {}", e))?;
    let email_verified_attribute = AttributeType::builder().name("email_verified").value("true").build().map_err(|e| format!("Failed to build email_verified attribute: {}", e))?;

    // Call admin_create_user
    cognito_client
        .admin_create_user()
        .user_pool_id(user_pool_id)
        .username(email)
        .user_attributes(email_attribute)
        .user_attributes(email_verified_attribute)
        .send()
        .await
        .map_err(|e| format!("Failed to create user: {}", e))?;

    // Optionally set permanent password here (admin_set_user_password)
    // TODO: INSECURE
    cognito_client
        .admin_set_user_password()
        .user_pool_id(user_pool_id)
        .username(email)
        .password("Default Password")
        .permanent(true)
        .send()
        .await
        .map_err(|e| format!("Failed to set password: {}", e))?;

    if role == UserRole::Admin {
        cognito_client
            .admin_add_user_to_group()
            .user_pool_id(user_pool_id)
            .username(email)
            .group_name(app_config.aws_cognito_admin_group_name.clone())
            .send()
            .await
            .map_err(|e| format!("Failed to add user to group {}: {}", app_config.aws_cognito_admin_group_name.clone(), e))?;
    }
    // Add user to agent group
    cognito_client
        .admin_add_user_to_group()
        .user_pool_id(user_pool_id)
        .username(email)
        .group_name(app_config.aws_cognito_agent_group_name.clone())
        .send()
        .await
        .map_err(|e| format!("Failed to add user to group {}: {}", app_config.aws_cognito_agent_group_name.clone(), e))?;

    // remove
    let user = get_user_info(&cognito_client, user_pool_id, email).await?;
    if true {
        return Ok(user);
    }

    Err(format!("user {} already registered", email))
}



pub async fn login(app_config: &AppConfigWithAwsClients) -> Result<String, String> {
    
    let (pkce_challenge, _pkce_verifier) = PkceCodeChallenge::new_random_sha256();
    let oauth_client = &app_config.aws_oauth_client;
    let (auth_url, _csrf_token) = oauth_client
        .authorize_url(CsrfToken::new_random)
        .set_pkce_challenge(pkce_challenge)
        .url();
    Ok(auth_url.to_string())
}

pub async fn get_token (app_config: &AppConfigWithAwsClients, code:&String) -> Result<StandardTokenResponse<EmptyExtraTokenFields, BasicTokenType>, std::string::String> {
    let oauth_client = &app_config.aws_oauth_client;
    let http_client = reqwest::ClientBuilder::new()
        // Following redirects opens the client up to SSRF vulnerabilities.
        .redirect(reqwest::redirect::Policy::none())
        .build()
        .expect("Client should build");

    let token_result = oauth_client
            .exchange_code(oauth2::AuthorizationCode::new(code.clone()))
            .request_async(&http_client)
            .await
            .map_err(|e| e.to_string())?;
    Ok(token_result)
}

// pub fn update_user(user_config: UserConfig) -> Result<User, String> {
//     let user_id = user_config.user_id;
//     let status = user_config.status;

//     if true {
//         // return Ok()
//     }

//     Err(format!("failed to update user: {} status", user_id))

// }

// pub fn disable_user(user_config: UserConfig) -> Result<User, String> {
//     let status = &user_config.status;
//     if *status != UserConfigStatus::Disabled {
//         return Err("endpoint only allows disabling".to_string());
//     }
//     update_user(user_config)
// }




pub async fn authenticate_with_mfa(
    client: &aws_sdk_cognitoidentityprovider::Client,
    client_id: &str,
    username: &str,
    password: &str,
    mfa_code: Option<String>, // initially None, then Some(code) after challenge
) -> Result<AuthenticatedResponse, String> {
    if mfa_code.is_none() {
        // Step 1: Initiate auth with username & password
        let resp = client
            .initiate_auth()
            .auth_flow(AuthFlowType::UserPasswordAuth)
            .client_id(client_id)
            .auth_parameters("USERNAME", username)
            .auth_parameters("PASSWORD", password)
            .send()
            .await
            .map_err(|e| format!("Failed to initiate auth: {}", e))?;

        if let Some(challenge_name) = resp.challenge_name {
            match challenge_name {
                ChallengeNameType::SmsMfa | ChallengeNameType::SoftwareTokenMfa => {
                    // MFA required: inform your app to ask user for MFA code
                    return Err("MFA required".into());
                }
                _ => return Err(format!("Unexpected challenge: {:?}", challenge_name)),
            }
        }

        if let Some(auth_result) = resp.authentication_result {
            match (
                auth_result.id_token,
                auth_result.access_token,
                auth_result.refresh_token,
                auth_result.expires_in,
            ) {
                (Some(id_token), Some(access_token), Some(refresh_token), expires_in) => {
                    return Ok(AuthenticatedResponse{
                        id_token: id_token,
                        access_token: access_token,
                        refresh_token: refresh_token,
                        expires_in: expires_in
                    })
                }
                _ => {
                    return Err("Missing token fields in authentication result".into());
                }
            }
        }

        Err("Authentication failed: no token returned".into())
    } else {
        // Step 4: Respond to MFA challenge with code
        let resp = client
            .respond_to_auth_challenge()
            .client_id(client_id)
            .challenge_name(ChallengeNameType::SmsMfa) // or SoftwareTokenMfa, depends on your setup
            .challenge_responses("USERNAME", username)
            .challenge_responses("SMS_MFA_CODE", mfa_code.unwrap())
            .send()
            .await
            .map_err(|e| format!("Failed to respond to auth challenge: {}", e))?;

        if let Some(auth_result) = resp.authentication_result {
            match (
                auth_result.id_token,
                auth_result.access_token,
                auth_result.refresh_token,
                auth_result.expires_in,
            ) {
                (Some(id_token), Some(access_token), Some(refresh_token), expires_in) => {
                    return Ok(AuthenticatedResponse{
                        id_token: id_token,
                        access_token: access_token,
                        refresh_token: refresh_token,
                        expires_in: expires_in
                    })
                }
                _ => {
                    return Err("Missing token fields in authentication result".into());
                }
            }            
        }
        Err("MFA authentication failed".into())
    }
}

pub async fn get_user_info(
    cognito_client: &aws_sdk_cognitoidentityprovider::Client,
    user_pool_id: &str,
    username: &str,
) -> Result<User, String> {
    let resp = cognito_client
        .admin_get_user()
        .user_pool_id(user_pool_id)
        .username(username)
        .send()
        .await
        .map_err(|e| format!("Failed to get user info: {}", e))?;

    let user_status = resp.user_status.map(|status| status.as_str().to_string());

    let mut attributes = HashMap::new();

    if let Some(user_attributes) = resp.user_attributes {
        for attr in user_attributes {
            let name = attr.name;
            let value = attr.value.unwrap_or_default();
            attributes.insert(name, value);
        }
    }

    Ok(User {
        username: resp.username,
        user_status,
        attributes,
    })
}



// no need auth_url, no need redirect_url
// use reqwest::Client;
// use serde::Deserialize;
// use std::collections::HashMap;

// #[derive(Debug, Deserialize)]
// pub struct CognitoTokenResponse {
//     pub access_token: String,
//     pub id_token: String,
//     pub refresh_token: Option<String>,
//     pub expires_in: i64,
//     pub token_type: String,
// }

// pub async fn exchange_password_for_tokens(
//     cognito_domain: &str,
//     client_id: &str,
//     username: &str,
//     password: &str,
// ) -> Result<CognitoTokenResponse, reqwest::Error> {
//     let token_url = format!("{}/oauth2/token", cognito_domain);

//     let mut form = HashMap::new();
//     form.insert("grant_type", "password");
//     form.insert("client_id", client_id);
//     form.insert("username", username);
//     form.insert("password", password);
//     form.insert("scope", "openid email profile"); // adjust scopes

//     let client = Client::new();
//     let res = client
//         .post(&token_url)
//         .header("Content-Type", "application/x-www-form-urlencoded")
//         .form(&form)
//         .send()
//         .await?;

//     res.json::<CognitoTokenResponse>().await
// }
