#!/bin/bash
set -e

echo "Cleaning up..."
rm -f lambda_function.zip
rm -rf lambda-package
mkdir lambda-package

echo "Copying code..."
cp lambda/lambda_function.py lambda-package/
mkdir -p lambda-package/tmp
cp lambda/templates/report.html lambda-package/
cp lambda/templates/report.html lambda-package/tmp/

echo "Installing requests..."
cd lambda-package
pip install requests pytz -t .

echo "Creating ZIP..."
zip -r ../lambda_function.zip .

echo "✅ lambda_function.zip created!"
