use crate::{error::ServiceError, services::user_utils::{is_authorized, UserRole}};

pub fn authorisation_check(
    access_role: &UserRole,
    user_roles: &Vec<UserRole>
) -> Result<(), ServiceError>{
    match access_role {
    // create a superuser not allowed
        UserRole::Superadmin => {
                return Err(ServiceError::BadRequest {
                error_message: "Not allowed to create superadmin".to_string(),
            });
        },

        // create an admin
        UserRole::Admin => if !is_authorized(&user_roles, &UserRole::Superadmin) {
            return Err(ServiceError::Unauthorized { error_message: format!("Insufficient privileges" ) });
        },
        UserRole::Agent => if !is_authorized(&user_roles, &UserRole::Admin) {
            return Err(ServiceError::Unauthorized { error_message: format!("Insufficient privileges") });
        },
    }
    Ok(())
}