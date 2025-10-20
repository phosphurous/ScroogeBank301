use serde::{Deserialize, Serialize};

#[derive(Debug, Serialize, Deserialize)]
pub struct ResponseBody<T> 
where
    T: serde::Serialize,
{
    pub message: String,
    pub data: T,
}

impl<T> ResponseBody<T> 
where
    T: serde::Serialize
{
    pub fn new(message: &str, data: T) -> ResponseBody<T> {
        ResponseBody {
            message: message.to_string(),
            data,
        }
    }
}