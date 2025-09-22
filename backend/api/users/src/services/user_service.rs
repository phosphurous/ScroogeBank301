use crate::{
    utils::aws::init::get_cognito_client,
    models::user::{SignUpForm, User, UserConfig, UserConfigStatus}
};


pub fn create_user(sign_up_form: SignUpForm) -> Result<User, String>{
    let email = sign_up_form.email;
    
    // remove
    let user = User{email: email.clone()};

    // TODO: REPLACE WITH COGNITO CREATE FUNCTION
    if true {
        return Ok(user);
    }

    Err(format!("user {} already registered", email))
}



pub fn update_user(user_config: UserConfig) -> Result<User, String> {
    let user_id = user_config.user_id;
    let status = user_config.status;

    if true {
        // return Ok()
    }

    Err(format!("failed to update user: {} status", user_id))

}

pub fn disable_user(user_config: UserConfig) -> Result<User, String> {
    let status = &user_config.status;
    if *status != UserConfigStatus::Disabled {
        return Err("endpoint only allows disabling".to_string());
    }
    update_user(user_config)
}