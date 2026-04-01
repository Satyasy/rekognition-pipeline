import json
import boto3
import os
import urllib.parse

# Inisialisasi AWS Clients
s3 = boto3.client('s3')
rekognition = boto3.client('rekognition', region_name='us-east-1') #

# Sesuai spesifikasi, hasil diarahkan ke lks-output-bucket
OUTPUT_BUCKET = os.environ.get('OUTPUT_BUCKET', 'lks-output-bucket')

def lambda_handler(event, context):
    for record in event['Records']:
        # Mengambil input bucket dan key dari S3 Event Trigger
        input_bucket = record['s3']['bucket']['name']
        key = urllib.parse.unquote_plus(record['s3']['object']['key'])

        try:
            # Memanggil API detect_labels
            response = rekognition.detect_labels(
                Image={'S3Object': {'Bucket': input_bucket, 'Name': key}},
                MaxLabels=10
            )

            # Format list label
            labels = []
            for label in response['Labels']:
                labels.append({
                    "name": label['Name'],
                    "confidence": round(label['Confidence'], 2)
                })

            # Menyusun expected output JSON
            result_data = {
                "source": f"s3://{input_bucket}/{key}",
                "labels": labels
            }

            # Transformasi nama file: hilangkan ekstensi lalu tambah _rekognitioned.json
            base_name, _ = os.path.splitext(key)
            output_key = f"{base_name}_rekognitioned.json"

            # Simpan JSON hasil ke output bucket via put_object
            s3.put_object(
                Bucket=OUTPUT_BUCKET,
                Key=output_key,
                Body=json.dumps(result_data),
                ContentType='application/json'
            )

            print(f"Successfully processed {key} and saved to {output_key}")

        except Exception as e:
            print(f"Error processing object {key} from bucket {input_bucket}: {str(e)}")
            raise e