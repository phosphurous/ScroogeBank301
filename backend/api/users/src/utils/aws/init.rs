use crate::config::init::AppConfig;
use aws_config::{
    self,
    meta::region::RegionProviderChain,
    BehaviorVersion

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
    let region_provider = RegionProviderChain::default_provider().or_else("us-east-1");
    let shared_config = aws_config::defaults(BehaviorVersion::latest()).region(region_provider).load().await;
    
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
