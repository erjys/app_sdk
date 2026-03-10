# Shuffle app_sdk Setup Guide for Windows with Docker Desktop

This guide will help you set up and run the Shuffle app_sdk locally on your Windows machine using Docker Desktop.

## Prerequisites

- Docker Desktop installed and running on Windows
- Git installed
- PowerShell or Command Prompt

## Step 1: Clone the Repository

If you haven't already cloned the repository:

```powershell
cd D:\source\repos\test
git clone https://github.com/Shuffle/app_sdk.git
cd app_sdk
```

## Step 2: Build the Docker Image

The Docker image may not be available on Docker Hub for your platform (linux/amd64), so we'll build it locally:

```powershell
docker build -t frikky/shuffle:app_sdk .
```

This will take a few minutes as it downloads the base Python Alpine image and installs all dependencies.

## Step 3: Verify the Image

Check that the image was built successfully:

```powershell
docker images frikky/shuffle:app_sdk
```

You should see output showing the image with a size of approximately 493MB.

## Step 4: Test the Setup

### Option A: Test with a Simple Python App (Recommended)

1. Create a test app file `test_app.py`:

```python
from shuffle_sdk import AppBase

class TestApp(AppBase):
    def hello_world(self, name="World"):
        """A simple hello world function"""
        return f"Hello {name}! The app_sdk is working correctly."

if __name__ == "__main__":
    TestApp.run()
```

2. Run the test app using Docker:

```powershell
# From the app_sdk directory
docker run --rm -v ${PWD}:/app/test frikky/shuffle:app_sdk python3 /app/test/test_app.py --standalone --action=hello_world name="Your Name"
```

### Option B: Test with walkoff_app_sdk (For Custom Apps)

If you're developing custom apps that use `walkoff_app_sdk`, test the import:

```powershell
docker run --rm frikky/shuffle:app_sdk python3 -c "from walkoff_app_sdk.app_base import AppBase; print('Success!')"
```

Or test with the full module import:

```powershell
docker run --rm frikky/shuffle:app_sdk python3 -c "from walkoff_app_sdk import AppBase; print('Success!')"
```

### Option C: Run Standalone Python Command

You can also run Python commands directly in the container:

```powershell
docker run --rm frikky/shuffle:app_sdk python3 -c "from shuffle_sdk import AppBase; print('SDK imported successfully!')"
```

## Step 5: Using the Image in Your Projects

You can now use this image as a base for your Shuffle apps. Here's an example Dockerfile:

```dockerfile
FROM frikky/shuffle:app_sdk as base

FROM base as builder
RUN apk --no-cache add --update alpine-sdk libffi libffi-dev musl-dev openssl-dev
RUN mkdir /install
WORKDIR /install
COPY requirements.txt /requirements.txt
RUN pip install --prefix="/install" -r /requirements.txt

FROM base
COPY --from=builder /install /usr/local
COPY src /app
WORKDIR /app
CMD python app.py --log-level DEBUG
```

## Common Issues and Solutions

### Issue: "no matching manifest for linux/amd64"

**Solution**: Build the image locally as described in Step 2. The image on Docker Hub may not have the correct platform manifest.

### Issue: Volume mounting doesn't work

**Solution**: In PowerShell, use `${PWD}` for the current directory. In Command Prompt, use `%CD%`. Make sure Docker Desktop has file sharing enabled for your drive.

### Issue: Permission denied errors

**Solution**: Ensure Docker Desktop is running and you have the necessary permissions. On Windows, Docker Desktop runs as a service, so permissions should typically be handled automatically.

### Issue: ModuleNotFoundError: No module named 'walkoff_app_sdk.shuffle_sdk'

**Solution**: This has been fixed in the Dockerfile. The issue was that `__init__.py` was trying to import from `.shuffle_sdk` but the file was renamed to `app_base.py`. The Dockerfile now creates a correct `__init__.py` that imports from `.app_base`. Rebuild the image if you encounter this:

```powershell
docker build -t frikky/shuffle:app_sdk .
```

## Next Steps

- Create your own Shuffle apps using the SDK
- Refer to the main [README.md](README.md) for usage examples
- Check out example apps at [https://github.com/shuffle/python-apps](https://github.com/shuffle/python-apps)

## Additional Resources

- [Shuffle App Creation Documentation](https://shuffler.io/docs/app_creation)
- [Shuffle SDK PyPI Package](https://pypi.org/project/shuffle-sdk/)
- [Docker Desktop Documentation](https://docs.docker.com/desktop/)

## Testing with Standalone Mode

You can test individual functions using the standalone mode:

```powershell
docker run --rm -v ${PWD}:/app/test frikky/shuffle:app_sdk python3 /app/test/your_app.py --standalone --action=function_name param1=value1 param2=value2
```

The output will show the result of your function execution.

