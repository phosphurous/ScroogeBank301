use std::collections::HashMap;
use crate::models::user::User;
use serde::{Deserialize, Serialize};

#[derive(Clone, Debug, Serialize, Deserialize, PartialEq)]
#[serde(rename_all = "lowercase")]
pub enum UserRole {
    Superadmin,
    Admin,
    Agent,
}

impl TryFrom <&str> for UserRole {
    type Error = String;

    fn try_from(value: &str) -> Result<Self, Self::Error> {
        match value  {
            "superadmin" => Ok(UserRole::Superadmin),
            "admin" => Ok(UserRole::Admin),
            "agent" => Ok(UserRole::Agent),
            other => Err(format!("Unknown role {}", other)),
        }
    }
}

impl std::fmt::Display for UserRole {
    fn fmt(&self, f: &mut std::fmt::Formatter) -> std::fmt::Result {
        let s = match self {
            UserRole::Superadmin => "superadmin",
            UserRole::Admin => "admin",
            UserRole::Agent => "agent"
        };
        write!(f, "{}", s)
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

    let groups_resp = cognito_client
        .admin_list_groups_for_user()
        .user_pool_id(user_pool_id)
        .username(username)
        .send()
        .await
        .map_err(|e| format!("Failed to get user info: {}", e))?;
    let groups: Vec<String> = groups_resp
            .groups()
            .iter()
            .filter_map(|g| g.group_name().map(|s| s.to_string()))
            .collect();

    let user_status = resp.user_status.map(|status| status.as_str().to_string());
    let is_enabled = resp.enabled;

// check if device registered
    // let mfa_device_registered = resp.mfa_options
    //     .as_ref()
    //     .map_or(false, |options| {
    //         options.iter().any(|opt| opt.delivery_medium.as_deref() == Some("SOFTWARE_TOKEN_MFA"))
    //     });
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
        is_enabled,
        groups
    })
}

pub async fn get_user_roles(client: &aws_sdk_cognitoidentityprovider::Client, user_pool_id: &str, username: &str) -> Result<Vec<UserRole>, String> {
    let resp = client.admin_list_groups_for_user()
        .user_pool_id(user_pool_id)
        .username(username)
        .send()
        .await
        .map_err(|e| e.to_string())?;
    
    let roles: Vec<UserRole> = resp.groups
        .unwrap_or_default()
        .into_iter()
        .filter_map(|group| {
            let name = group.group_name.unwrap();
            match UserRole::try_from(name.as_str()) {
                Ok(role) => Some(role),
                Err(e) => {
                    log::debug!("{}", e);
                    None
                }
            }
                
        })
        .collect();

    Ok(roles)
}

// RBAC
pub fn is_authorized(current_roles: &Vec<UserRole>, required_permission: &UserRole) -> bool {
    match required_permission {
        UserRole::Superadmin => current_roles.contains(&UserRole::Superadmin),
        UserRole::Admin => {
            current_roles.contains(&UserRole::Superadmin) || current_roles.contains(&UserRole::Admin) 
        }
        UserRole::Agent => true,
    }
}