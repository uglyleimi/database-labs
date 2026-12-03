from flask import Blueprint, jsonify, request
from sqlalchemy.exc import SQLAlchemyError
from app.config.bd import db
from app.movies.service import MovieService

movie_bp = Blueprint('movie_bp', __name__)

@movie_bp.route('/movies', methods=['GET'])
def get_movies():
    movies = MovieService.get_movies()
    return jsonify(movies), 200

@movie_bp.route('/movies/<int:movie_id>', methods=['GET'])
def get_movie(movie_id):
    movie = MovieService.get_movie(movie_id)
    if not movie:
        return jsonify({"error": "Movie not found"}), 404
    return jsonify(movie), 200

@movie_bp.route('/movies', methods=['POST'])
def add_movie():
    data = request.get_json(silent=True) or {}
    if not data.get('title') or data.get('release_year') is None:
        return jsonify({"error": "Fields 'title' and 'release_year' are required"}), 400
    try:
        new_movie = MovieService.create_movie(data)
    except SQLAlchemyError as e:
        db.session.rollback()
        return jsonify({"error": str(e.orig) if getattr(e, 'orig', None) else str(e)}), 400
    return jsonify(new_movie), 201

@movie_bp.route('/movies/<int:movie_id>', methods=['PUT'])
def update_movie(movie_id):
    data = request.json
    updated_movie = MovieService.update_movie(movie_id, data)
    if not updated_movie:
        return jsonify({"error": "Movie not found"}), 404
    return jsonify(updated_movie), 200

@movie_bp.route('/movies/<int:movie_id>', methods=['DELETE'])
def delete_movie(movie_id):
    try:
        success = MovieService.delete_movie(movie_id)
    except SQLAlchemyError as e:
        db.session.rollback()
        return jsonify({"error": str(e.orig) if getattr(e, 'orig', None) else str(e)}), 409
    if not success:
        return jsonify({"error": "Movie not found"}), 404
    return jsonify({"message": "Movie deleted successfully"}), 200

@movie_bp.route('/countries/movies', methods=['GET'])
def get_all_countries_movies():
    return jsonify(MovieService.get_countries_with_movies()), 200

@movie_bp.route('/countries/<int:country_id>/movies', methods=['GET'])
def get_country_movies(country_id):
    result = MovieService.get_movies_by_country(country_id)
    if not result:
        return jsonify({"error": "Country not found"}), 404
    return jsonify(result), 200

@movie_bp.route('/movies/<int:movie_id>/genres', methods=['GET'])
def get_movie_genres(movie_id):
    result = MovieService.get_genres_by_movie(movie_id)
    if not result:
        return jsonify({"error": "Movie not found"}), 404
    return jsonify(result), 200

@movie_bp.route('/genres/<int:genre_id>/movies', methods=['GET'])
def get_genre_movies(genre_id):
    result = MovieService.get_movies_by_genre(genre_id)
    if not result:
        return jsonify({"error": "Genre not found"}), 404
    return jsonify(result), 200
