import subprocess
import sys
import os

def run_command(command):
    """Runs a shell command and streams its output."""
    print(f"\n--- Running: {' '.join(command)} ---")
    process = subprocess.Popen(command, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, bufsize=1)
    
    for line in iter(process.stdout.readline, ''):
        print(line, end='')
    
    process.wait()
    
    if process.returncode != 0:
        print(f"\n--- ERROR: Command failed with exit code {process.returncode} ---")
        sys.exit(1)
    
    print("--- Command completed successfully ---")

def create_deployment_package():
    """Automates the Docker build process for the Lambda package."""
    image_tag = "lambda-builder"
    container_name = "temp-lambda-container"
    output_file = "deployment-package.zip"

    if not os.path.exists("Dockerfile"):
        print("Error: Dockerfile not found in the current directory.")
        sys.exit(1)

    try:
        # Build the Docker image from the Dockerfile
        run_command(["docker", "build", "-t", image_tag, "."])

        # Create a container from the image
        run_command(["docker", "create", "--name", container_name, image_tag])

        # Copy the finished .zip file out of the container
        run_command(["docker", "cp", f"{container_name}:/var/task/{output_file}", "."])

        print(f"\n✅ Success! '{output_file}' has been created in your project directory.")

    finally:
        # Ensure the temporary container is always removed, even if a step fails
        print("\n--- Cleaning up temporary container ---")
        subprocess.run(["docker", "rm", container_name], capture_output=True, text=True)

if __name__ == "__main__":
    create_deployment_package()