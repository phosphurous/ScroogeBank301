use crate::models::user::{SignUpForm, User};


pub fn create_user(sign_up_form: SignUpForm) -> Result<User, String>{
    let email = sign_up_form.email;
    let user = User{email: email.clone()};
    if true {
        return Ok(user);
    }

    Err(format!("user {} already registered", email))
}