from app.config.bd import db

movie_genres = db.Table(
    'movie_genres',
    db.Column('movie_id', db.Integer, db.ForeignKey('movies.movie_id'), primary_key=True),
    db.Column('genre_id', db.Integer, db.ForeignKey('genres.genre_id'), primary_key=True)
)

class Country(db.Model):
    __tablename__ = 'countries'

    country_id = db.Column(db.Integer, primary_key=True, autoincrement=True)
    name = db.Column(db.String(50), nullable=False, unique=True)

    movies = db.relationship('Movie', backref='country', lazy=True)

    def to_dict(self):
        return {
            "country_id": self.country_id,
            "name": self.name
        }

    def to_dict_with_movies(self):
        return {
            "country_id": self.country_id,
            "name": self.name,
            "movies": [movie.to_dict() for movie in self.movies]
        }

class Genre(db.Model):
    __tablename__ = 'genres'

    genre_id = db.Column(db.Integer, primary_key=True, autoincrement=True)
    name = db.Column(db.String(50), nullable=False, unique=True)

    def to_dict(self):
        return {
            "genre_id": self.genre_id,
            "name": self.name
        }

class Movie(db.Model):
    __tablename__ = 'movies'

    movie_id = db.Column(db.Integer, primary_key=True, autoincrement=True)
    title = db.Column(db.String(100), nullable=False)
    description = db.Column(db.Text)
    release_year = db.Column(db.Integer, nullable=False)
    country_id = db.Column(db.Integer, db.ForeignKey('countries.country_id'))

    genres = db.relationship('Genre', secondary=movie_genres, backref=db.backref('movies', lazy=True))

    def to_dict(self):
        return {
            "movie_id": self.movie_id,
            "title": self.title,
            "description": self.description,
            "release_year": self.release_year,
            "country_id": self.country_id,
            "country_name": self.country.name if self.country else None
        }
