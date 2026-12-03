import os
from dotenv import load_dotenv
from flask import Flask
from app.config.bd import db
from app.movies.controller import movie_bp
from app.movies.stored_controller import stored_bp

load_dotenv()

app = Flask(__name__)

app.config['SQLALCHEMY_DATABASE_URI'] = os.environ['DATABASE_URL']
app.config['SQLALCHEMY_TRACK_MODIFICATIONS'] = False

db.init_app(app)

app.register_blueprint(movie_bp)
app.register_blueprint(stored_bp)

if __name__ == '__main__':
    with app.app_context():
        db.create_all()
    app.run(debug=True, port=5000)
