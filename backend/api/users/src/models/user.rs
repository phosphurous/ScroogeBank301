use serde::{Deserialize, Serialize};

#[derive(Serialize, Deserialize)]
pub struct SignUpForm {
    pub email: String
}

#[derive(Clone, Serialize)]
pub struct User {
    pub email: String,
}