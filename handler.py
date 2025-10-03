# handler.py (Final Version)

import boto3
import os
import uuid
import traceback
from PIL import Image
from resizeimage import resizeimage
import urllib.parse # <-- 1. IMPORT THE LIBRARY

s3_client = boto3.client('s3')
THUMBNAIL_SIZE = (250, 250)

def resize_image(image_path, resized_path):
    with Image.open(image_path) as image:
        resized_image = image.resize(THUMBNAIL_SIZE)
        resized_image.save(resized_path, "JPEG")

def handler(event, context):
    destination_bucket = os.environ.get('DESTINATION_BUCKET_NAME')
    
    for record in event['Records']:
        try:
            source_bucket = record['s3']['bucket']['name']
            
            # 2. DECODE THE OBJECT KEY
            source_key = urllib.parse.unquote_plus(record['s3']['object']['key'])
            
            original_filename = os.path.basename(source_key)
            
            tmp_dir = f"/tmp/{uuid.uuid4()}"
            os.makedirs(tmp_dir)
            
            download_path = f"{tmp_dir}/{original_filename}"
            upload_path = f"{tmp_dir}/resized-{os.path.splitext(original_filename)[0]}.jpg"
            destination_key = f"resized/resized-{os.path.splitext(original_filename)[0]}.jpg"

            s3_client.download_file(source_bucket, source_key, download_path)
            resize_image(download_path, upload_path)
            s3_client.upload_file(
                upload_path,
                destination_bucket,
                destination_key,
                ExtraArgs={'ContentType': 'image/jpeg'}
            )
        except Exception:
            print(f"Error processing record: {record}")
            print(traceback.format_exc())
            
    return {'statusCode': 200, 'body': 'Processing complete'}