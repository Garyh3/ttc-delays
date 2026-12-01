import boto3

BUCKET = "jobwatch-raw"
PROFILE = "jobwatch"
REGION = "us-east-1"


def make_client(profile=PROFILE, region=REGION):
    return boto3.Session(profile_name=profile, region_name=region).client("s3")


def upload_bytes(client, bucket, key, body, content_type):
    client.put_object(Bucket=bucket, Key=key, Body=body, ContentType=content_type)