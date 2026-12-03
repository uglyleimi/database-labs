from app.config.bd import db
from app.models import Movie, Country, Genre

class MovieDAO:
    @staticmethod
    def get_all_movies():
        return Movie.query.all()

    @staticmethod
    def get_movie_by_id(movie_id):
        return Movie.query.get(movie_id)

    @staticmethod
    def add_movie(data):
        new_movie = Movie(
            title=data.get('title'),
            description=data.get('description'),
            release_year=data.get('release_year'),
            country_id=data.get('country_id')
        )
        db.session.add(new_movie)
        db.session.commit()
        return new_movie

    @staticmethod
    def update_movie(movie_id, data):
        movie = Movie.query.get(movie_id)
        if not movie:
            return None

        movie.title = data.get('title', movie.title)
        movie.description = data.get('description', movie.description)
        movie.release_year = data.get('release_year', movie.release_year)
        movie.country_id = data.get('country_id', movie.country_id)

        db.session.commit()
        return movie

    @staticmethod
    def delete_movie(movie_id):
        movie = Movie.query.get(movie_id)
        if not movie:
            return False

        db.session.execute(db.text("DELETE FROM reviews WHERE movie_id = :movie_id"), {"movie_id": movie_id})
        db.session.execute(db.text("DELETE FROM ratings WHERE movie_id = :movie_id"), {"movie_id": movie_id})
        db.session.execute(db.text("DELETE FROM movie_trivia WHERE movie_id = :movie_id"), {"movie_id": movie_id})
        db.session.execute(db.text("DELETE FROM movie_cast WHERE movie_id = :movie_id"), {"movie_id": movie_id})
        db.session.execute(db.text("DELETE FROM movie_genres WHERE movie_id = :movie_id"), {"movie_id": movie_id})

        db.session.delete(movie)
        db.session.commit()
        return True

    @staticmethod
    def get_all_countries():
        return Country.query.all()

    @staticmethod
    def get_country_by_id(country_id):
        return Country.query.get(country_id)

    @staticmethod
    def get_genre_by_id(genre_id):
        return Genre.query.get(genre_id)
