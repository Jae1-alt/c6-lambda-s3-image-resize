
So this is the very very very early draft of the read me for this project to build a Lambda function that will react to images uploaded to an S3 bucket and resize it, and place it in another S3 bucket.
In this project you will use terraform to create the S3 bucket, Lambda function and any associated roles and policies.

Before running the terraform files, you'll have to run the python function called 'build_package.py', which will create the necessary zip file, counting the needed python code and its dependencies, from an appropriate Docker image, to function properly a lambda environment. This was done to circumvent issues with dependencies like Pillow.

N.B. Docker Desktop is needed for this project.

### Steps:

- first run the 'build_package.py', python file, i.e. 
```
python3 build_package.py
```

- you can then run `terraform apply`, after which you would have created 2 unique buckets:
	- source bucket name should start with = "jae-alpha"
	- target bucket name should start with = "jae-beta"

- You can then look in your AWS console and see the buckets and test by uploading an image to the source bucket.

### Limitations

- Terraform destroy will not destroy buckets with images in then.

#### Please note that this version of the project is and early version and proof of concept, many changes to come.