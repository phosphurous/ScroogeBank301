use serde::{Deserialize, Serialize};

#[derive(Serialize, Deserialize)]
pub struct SignUpForm {
    pub email: String
}


#[derive(Serialize, Deserialize, PartialEq)]
pub enum UserConfigStatus {
    Disabled,
    Enabled
}

#[derive(Serialize, Deserialize)]
pub struct UserConfig {
    pub user_id: uuid::Uuid,
    pub status: UserConfigStatus,
}

#[derive(Clone, Serialize)]
pub struct User {
    pub email: String,
}