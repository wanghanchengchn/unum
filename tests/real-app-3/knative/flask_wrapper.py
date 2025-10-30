"""
Flask wrapper for Knative deployment
This wraps the Unum lambda_handler to make it compatible with Knative/HTTP
"""
import os
import sys
import json
from flask import Flask, request, jsonify

# Force unbuffered output for logs
sys.stdout = os.fdopen(sys.stdout.fileno(), 'w', buffering=1)
sys.stderr = os.fdopen(sys.stderr.fileno(), 'w', buffering=1)

# Import the lambda_handler from main.py
from main import lambda_handler

app = Flask(__name__)

@app.route('/', methods=['POST'])
def handle_request():
    """
    Handle incoming HTTP POST requests and forward to lambda_handler
    """
    try:
        # Get JSON payload from request
        event = request.get_json(force=True)
        
        # Create a dummy context (not used by Unum)
        class Context:
            pass
        context = Context()
        
        # Call the lambda_handler
        result = lambda_handler(event, context)
        
        # Return the result
        return jsonify(result), 200
    except Exception as e:
        print(f"[ERROR] Flask wrapper error: {e}")
        import traceback
        traceback.print_exc()
        return jsonify({"error": str(e)}), 500

@app.route('/health', methods=['GET'])
def health():
    """Health check endpoint"""
    return jsonify({"status": "healthy"}), 200

if __name__ == '__main__':
    port = int(os.environ.get('PORT', 8080))
    app.run(host='0.0.0.0', port=port)




