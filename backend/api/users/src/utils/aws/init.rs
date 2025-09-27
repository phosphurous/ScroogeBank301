use crate::config::init::AppConfig;
use aws_config::{
    self,
    BehaviorVersion, Region
};

use aws_sdk_cognitoidentityprovider::{
    config::endpoint::{
        Endpoint,ResolveEndpoint, EndpointFuture, Params
    },
    Client, config::Builder
};

#[derive(Debug)]
struct StageResolver { stage: String }
impl ResolveEndpoint for StageResolver {
    fn resolve_endpoint(&self, _params: &Params) -> EndpointFuture<'_> {
        let stage = &self.stage;
        EndpointFuture::ready(Ok(Endpoint::builder().url(format!("{stage}")).build()))
    }
}

pub async fn get_cognito_client(app_config:&AppConfig) -> Client {
    let shared_config = aws_config::defaults(BehaviorVersion::latest())
                                .region(Region::new(app_config.aws_region.clone()))
                                .load().await;
    
    let config = if app_config.deploy_env == "local" {
        let resolver = StageResolver { stage: app_config.cognito_endpoint.clone() };
        Builder::from(&shared_config)
            .endpoint_resolver(resolver)
            .build()
        }else {
            Builder::from(&shared_config).build()
        };
    Client::from_conf(config)
}
