from flask import Flask, request, jsonify
import boto3
import os
import json

app = Flask(__name__)

s3 = boto3.client('s3', region_name='us-east-1') 
OUTPUT_BUCKET = os.environ.get('OUTPUT_BUCKET', 'lks-output-bucket')

@app.route('/health', methods=['GET'])
def health_check():
    # Mengembalikan status ok sesuai expected output GET /health
    return jsonify({"status": "ok"})

@app.route('/result', methods=['GET'])
def get_result():
    # Endpoint GET /result?file=xxx.json
    file_key = request.args.get('file')
    if not file_key:
        return jsonify({"error": "Missing 'file' parameter"}), 400

    try:
        # Baca JSON hasil menggunakan get_object
        response = s3.get_object(Bucket=OUTPUT_BUCKET, Key=file_key)
        data = json.loads(response['Body'].read().decode('utf-8'))
        return jsonify(data)
    except Exception as e:
        return jsonify({"error": str(e)}), 404

if __name__ == '__main__':
    # Aplikasi berjalan pada port 8080 sesuai arsitektur EKS
    app.run(host='0.0.0.0', port=8080)