from flask import Blueprint, request, jsonify
from sqlalchemy import text
from app.config.bd import db

stored_bp = Blueprint('stored_bp', __name__, url_prefix='/stored')

# 1. Параметризована вставка нового фільму
@stored_bp.route('/movies', methods=['POST'])
def call_insert_movie():
    data = request.get_json()
    try:
        result = db.session.execute(
            text("CALL proc_insert_movie(:title, :desc, :year, :country_id)"),
            {
                "title": data.get("title"),
                "desc": data.get("description"),
                "year": data.get("release_year"),
                "country_id": data.get("country_id")
            }
        )
        row = result.fetchone()
        db.session.commit()
        return jsonify({"message": "Inserted via procedure", "new_movie_id": row[0] if row else None}), 201
    except Exception as e:
        db.session.rollback()
        return jsonify({"error": str(e)}), 400


# 2. Реалізація зв'язку M:M (за назвою фільму та жанру)
@stored_bp.route('/link-genre', methods=['POST'])
def call_link_movie_genre():
    data = request.get_json()
    try:
        result = db.session.execute(
            text("CALL proc_link_movie_genre(:movie_title, :genre_name)"),
            {
                "movie_title": data.get("movie_title"),
                "genre_name": data.get("genre_name")
            }
        )
        row = result.fetchone()
        db.session.commit()
        return jsonify({
            "message": "Linked successfully",
            "movie_id": row[0],
            "genre_id": row[1]
        }), 201
    except Exception as e:
        db.session.rollback()
        return jsonify({"error": str(e)}), 400


# 3. Пакетна вставка 10 рядків (Noname1..Noname10)
@stored_bp.route('/nonames', methods=['POST'])
def call_insert_nonames():
    try:
        result = db.session.execute(text("CALL proc_insert_10_nonames()"))
        row = result.fetchone()
        db.session.commit()
        return jsonify({"message": row[0] if row else "Done"}), 201
    except Exception as e:
        db.session.rollback()
        return jsonify({"error": str(e)}), 400


# 4. Виклик процедури, яка використовує користувацьку функцію AVG у SELECT
@stored_bp.route('/stats', methods=['GET'])
def call_movies_stats():
    try:
        result = db.session.execute(text("CALL proc_get_movies_stats()"))
        row = result.fetchone()
        return jsonify({
            "total_movies": row[0],
            "average_release_year": float(row[1])
        }), 200
    except Exception as e:
        return jsonify({"error": str(e)}), 400


# 5. Виклик процедури з курсором (створення 2 таблиць зі штампом часу)
@stored_bp.route('/split-cursor', methods=['POST'])
def call_split_cursor():
    try:
        result = db.session.execute(text("CALL proc_split_movies_cursor()"))
        row = result.fetchone()
        db.session.commit()
        return jsonify({
            "message": "Cursor executed successfully",
            "table_1": row[0],
            "table_2": row[1]
        }), 201
    except Exception as e:
        db.session.rollback()
        return jsonify({"error": str(e)}), 400
