"""
Veterinary Clinic Management System - Main Flask Application
Group 14 - Database Systems Project (CS 353)
"""

import os
from flask import Flask, jsonify
from flask_cors import CORS
from dotenv import load_dotenv

# Load environment variables
load_dotenv()

def create_app():
    """Application factory function"""
    app = Flask(__name__)
    
    # Configuration
    app.config['SQLALCHEMY_DATABASE_URI'] = os.getenv(
        'DATABASE_URL',
        'postgresql://vetclinic_user:secure_password@localhost:5432/vetclinic_db'
    )
    app.config['SQLALCHEMY_TRACK_MODIFICATIONS'] = False
    app.config['JSON_SORT_KEYS'] = False
    app.config['SECRET_KEY'] = os.getenv('SECRET_KEY', 'dev-key-change-in-production')
    
    # Enable CORS
    CORS(app)
    
    # Initialize database
    from database.connection import db
    db.init_app(app)
    
    # Import models to ensure they are registered
    from database.models import User
    
    # Create application context
    with app.app_context():
        # Create tables if they don't exist
        try:
            db.create_all()
        except Exception as e:
            print(f"Warning: Could not create tables: {e}")
    
    # Register error handlers
    @app.errorhandler(404)
    def not_found(error):
        return jsonify({'error': 'Resource not found'}), 404
    
    @app.errorhandler(500)
    def internal_error(error):
        return jsonify({'error': 'Internal server error'}), 500
    
    # Register health check endpoint
    @app.route('/health', methods=['GET'])
    def health():
        """Health check endpoint for Docker containers"""
        return jsonify({
            'status': 'healthy',
            'message': 'VetClinic API is running',
            'service': 'Backend'
        }), 200
    
    @app.route('/api', methods=['GET'])
    def index():
        """API root endpoint"""
        return jsonify({
            'name': 'VetClinic Management System API',
            'version': '1.0.0',
            'status': 'active',
            'endpoints': {
                'health': '/health',
                'users': '/api/users',
                'pets': '/api/pets',
                'appointments': '/api/appointments',
                'medicines': '/api/medicines'
            }
        }), 200
    
    # Register blueprints
    from api.auth_routes import auth_bp
    app.register_blueprint(auth_bp)
    
    return app

if __name__ == '__main__':
    app = create_app()
    app.run(
        host='0.0.0.0',
        port=int(os.getenv('API_PORT', 5000)),
        debug=os.getenv('FLASK_DEBUG', True)
    )
