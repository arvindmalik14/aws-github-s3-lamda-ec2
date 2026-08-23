package com.example.lambdadeploytrigger;

import com.amazonaws.services.lambda.runtime.Context;
import com.amazonaws.services.lambda.runtime.RequestHandler;
import com.amazonaws.services.lambda.runtime.events.S3Event;
import software.amazon.awssdk.services.codedeploy.CodeDeployClient;
import software.amazon.awssdk.services.codedeploy.model.CreateDeploymentRequest;
import software.amazon.awssdk.services.codedeploy.model.CreateDeploymentResponse;
import software.amazon.awssdk.services.codedeploy.model.RevisionLocation;
import software.amazon.awssdk.services.codedeploy.model.RevisionLocationType;
import software.amazon.awssdk.services.codedeploy.model.S3Location;
import software.amazon.awssdk.services.codedeploy.model.BundleType;

/**
 * Triggered by an S3 ObjectCreated event on the order-service deployment bundle.
 * Starts a CodeDeploy deployment of the new revision to the EC2 deployment group.
 */
public class DeployTriggerHandler implements RequestHandler<S3Event, String> {

    private final CodeDeployClient codeDeployClient = CodeDeployClient.create();

    private final String applicationName = System.getenv("CODEDEPLOY_APPLICATION_NAME");
    private final String deploymentGroupName = System.getenv("CODEDEPLOY_DEPLOYMENT_GROUP_NAME");

    @Override
    public String handleRequest(S3Event event, Context context) {
        StringBuilder deploymentIds = new StringBuilder();

        event.getRecords().forEach(record -> {
            String bucket = record.getS3().getBucket().getName();
            String key = record.getS3().getObject().getKey();

            context.getLogger().log("New object s3://" + bucket + "/" + key
                    + " — starting CodeDeploy deployment for " + applicationName);

            CreateDeploymentRequest request = CreateDeploymentRequest.builder()
                    .applicationName(applicationName)
                    .deploymentGroupName(deploymentGroupName)
                    .revision(RevisionLocation.builder()
                            .revisionType(RevisionLocationType.S3)
                            .s3Location(S3Location.builder()
                                    .bucket(bucket)
                                    .key(key)
                                    .bundleType(BundleType.ZIP)
                                    .build())
                            .build())
                    .description("Triggered by S3 ObjectCreated: " + key)
                    .build();

            CreateDeploymentResponse response = codeDeployClient.createDeployment(request);
            context.getLogger().log("Started deployment " + response.deploymentId());
            deploymentIds.append(response.deploymentId()).append(" ");
        });

        return deploymentIds.toString().trim();
    }
}
