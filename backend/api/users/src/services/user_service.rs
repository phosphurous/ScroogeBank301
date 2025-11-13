
use aws_sdk_cognitoidentityprovider::{ types::{AttributeType}};
use oauth2::{
    basic::BasicTokenType, 
    reqwest, CsrfToken, EmptyExtraTokenFields, StandardTokenResponse
};
use crate::{
    config::init::AppConfigWithAwsClients, 
    models::user::{
        DisableForm, MinUserDetails, SignUpForm, User, UserConfigStatus
    }, 
    services::user_utils::{UserRole, get_user_info}
};

// each user only need email => uid, role => group
pub async fn create_user(sign_up_form: SignUpForm, app_config: &AppConfigWithAwsClients) -> Result<User, String>{
    let cognito_client = app_config.aws_cognito_client.clone();

    let email = sign_up_form.email.as_str();
    let role = sign_up_form.role.clone();
    let user_pool_id = app_config.aws_cognito_user_pool_id.as_str();

    // Create user attributes
    let email_attribute = AttributeType::builder().name("email").value(email).build().map_err(|e| format!("Failed to build email attribute: {}", e))?;
    // let email_verified_attribute = AttributeType::builder().name("email_verified").value("true").build().map_err(|e| format!("Failed to build email_verified attribute: {}", e))?;

    // Call admin_create_user
    cognito_client
        .admin_create_user()
        .user_pool_id(user_pool_id)
        .username(email)
        .user_attributes(email_attribute)
        // .user_attributes(email_verified_attribute)
        .send()
        .await
        .map_err(|e| format!("Failed to create user: {}", e))?;

// local config only, will send pw for production
    if app_config.deploy_env == "local" {
        cognito_client
            .admin_set_user_password()
            .user_pool_id(user_pool_id)
            .username(email)
            .password("Default Password")
            .send()
            .await
            .map_err(|e| format!("Failed to set password: {}", e))?;
    }

    if role == UserRole::Admin {
        cognito_client
            .admin_add_user_to_group()
            .user_pool_id(user_pool_id)
            .username(email)
            .group_name(app_config.aws_cognito_admin_group_name.clone())
            .send()
            .await
            .map_err(|e| format!("Failed to add user to group {}: {}", app_config.aws_cognito_admin_group_name.clone(), e))?;
    }else if role == UserRole::Agent{
        // Add user to agent group
        cognito_client
            .admin_add_user_to_group()
            .user_pool_id(user_pool_id)
            .username(email)
            .group_name(app_config.aws_cognito_agent_group_name.clone())
            .send()
            .await
            .map_err(|e| format!("Failed to add user to group {}: {}", app_config.aws_cognito_agent_group_name.clone(), e))?;
    }

// need since enforced by user pool
    // cognito_client
    //     .admin_set_user_mfa_preference()
    //     .user_pool_id(user_pool_id)
    //     .username(email)
    //     .software_token_mfa_settings(
    //     SoftwareTokenMfaSettingsType::builder()
    //             .enabled(true)
    //             .preferred_mfa(true)
    //             .build()
    //     )
    //     .send()
    //     .await
    //     .map_err(|e| format!("Failed to set mfa preference: {}", e))?;

    let user = get_user_info(&cognito_client, user_pool_id, email).await?;
    Ok(user)

}

pub async fn get_users(
    app_config: &AppConfigWithAwsClients,
    role: &UserRole
) -> Result<Vec<MinUserDetails>, String> {
    let cognito_client = app_config.aws_cognito_client.clone();
    let user_pool_id = app_config.aws_cognito_user_pool_id.as_str();
    let group_name = match role {
        UserRole::Superadmin => app_config.aws_cognito_superadmin_group_name.as_str(),
        UserRole::Admin => app_config.aws_cognito_admin_group_name.as_str(),
        UserRole::Agent => app_config.aws_cognito_agent_group_name.as_str(),
    };
    let res = cognito_client
        .list_users_in_group()
        .user_pool_id(user_pool_id)
        .group_name(group_name)
        .send()
        .await
        .map_err(|e| format!{"failed to retrieve admins, {}", e})?;
    // log::debug!("all_users: {}, {}, {}", role,group_name, res.users().len());

    let mut users: Vec<MinUserDetails> = vec!();
    for user in res.users() {
        users.push(MinUserDetails{
            username: user.username().unwrap_or_default().to_string(),
            email: user.attributes().iter()
                    .find(|attr| attr.name() == "email")
                    .and_then(|attr| attr.value())
                    .unwrap_or_default()
                    .to_string(),
            is_enabled: user.enabled()
        });
    }
    // log::debug!("next tkoen: {}", res.next_token.clone().unwrap_or_default());
    Ok(users)
}

pub async fn login(app_config: &AppConfigWithAwsClients) -> Result<String, String> {
    
    // let (pkce_challenge, _pkce_verifier) = PkceCodeChallenge::new_random_sha256();
    let oauth_client = &app_config.aws_oauth_client;
    let (auth_url, _csrf_token) = oauth_client
        .authorize_url(CsrfToken::new_random)
        // .set_pkce_challenge(pkce_challenge)
        .add_extra_param("prompt", "login")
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

pub async fn change_user_status(
    disable_form: &DisableForm, app_config: &AppConfigWithAwsClients
) -> Result<User, String> {
    let cognito_client = app_config.aws_cognito_client.clone();
    let status = &disable_form.status;
    match status {
        UserConfigStatus::Disabled => {
            cognito_client.admin_disable_user()
                .user_pool_id(&app_config.aws_cognito_user_pool_id)
                .username(&disable_form.username)
                .send()
                .await
                .map_err(|e| format!("Failed to create user: {}", e))?;
            get_user_info(&cognito_client, &app_config.aws_cognito_user_pool_id, &disable_form.username).await
        },
        UserConfigStatus::Enabled => {
            cognito_client.admin_enable_user()
                .user_pool_id(&app_config.aws_cognito_user_pool_id)
                .username(&disable_form.username)
                .send()
                .await
                .map_err(|e| format!("Failed to create user: {}", e))?;
            get_user_info(&cognito_client, &app_config.aws_cognito_user_pool_id, &disable_form.username).await
        }
    }
}



pub fn logout(
    app_config: &AppConfigWithAwsClients
) -> Result<String, String> {
    let client_id = &app_config.aws_cognito_user_pool_client_id;
    let logout_uri = format!("{}/auth/logout", app_config.fe_domain);
    
    Ok(format!(
        "{}/logout?client_id={}&logout_uri={}", &app_config.logout_endpoint, client_id, logout_uri
    ))
}


// pub async fn reset_password(
//     app_config: &AppConfigWithAwsClients,
//     username: String
// ) -> Result<CodeDeliveryDetails, String> {
//     let client_id = &app_config.aws_cognito_user_pool_client_id;
//     let cognito_client = &app_config.aws_cognito_client;

//     // let response = cognito_client.forgot_password()
//     let response = cognito_client.forgot_password()
//         // .client_id(client_id)
//         .client_id(client_id)
//         .username(&username)
//         .send()
//         .await
//         .map_err(|e| format!("failed to initiate forget password, {}", e))?;
    
//     match response.code_delivery_details() {
//         Some(code_delivery_details) => Ok(CodeDeliveryDetails {
//             destination: code_delivery_details.destination().map(|c| c.to_string()),
//             delivery_medium: code_delivery_details.delivery_medium().map(|m| m.to_string()),
//             attribute_name: code_delivery_details.attribute_name().map(|a| a.to_string())
//         }),
//         None => Err(format!("no code delivery details"))
//     }
// }

pub async fn reset_password(
    app_config: &AppConfigWithAwsClients,
    username: String
) -> Result<(), String> {
    let user_pool_id = &app_config.aws_cognito_user_pool_id;
    let cognito_client = &app_config.aws_cognito_client;

    cognito_client.admin_reset_user_password()
        // .client_id(client_id)
        .user_pool_id(user_pool_id)
        .username(&username)
        .send()
        .await
        .map_err(|e| format!("failed to initiate reset password, {}", e))?;

    Ok(())
}

