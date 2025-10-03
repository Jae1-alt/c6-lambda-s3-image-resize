# Use the official AWS base image for Python 3.9 on x86_64 architecture
FROM public.ecr.aws/lambda/python:3.9-x86_64

# Set the working directory inside the container
WORKDIR /var/task

# THIS IS THE NEW LINE:
# Install the 'zip' utility using the yum package manager.
# The -y flag automatically answers 'yes' to the installation prompt.
RUN yum install -y zip

# Copy only the requirements file first to leverage Docker's layer caching
COPY requirements.txt .

# Create a 'package' directory to hold our files
RUN mkdir package

# Install dependencies from requirements.txt directly into the 'package' directory
RUN pip3 install -r requirements.txt -t ./package

# Copy your Lambda function code into the same 'package' directory
COPY handler.py ./package

# Create the zip file as part of the build process.
# This will now succeed because the 'zip' command exists.
RUN cd package && zip -r9 /var/task/deployment-package.zip .
