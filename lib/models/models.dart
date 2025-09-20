class MovieModel {
  String? id;
  String? title;
  String? originalTitle;
  String? overview;
  int? releaseYear;
  int? rating;
  int? runtime;
  List<String>? genres;
  List<String>? directors;
  List<String>? cast;
  String? verticalPoster;
  String? horizontalPoster;
  Map<String, List<StreamingService>>? streamingOptions;
  String itemType;
  String showType;

  MovieModel({
    this.id,
    this.title,
    this.originalTitle,
    this.overview,
    this.releaseYear,
    this.rating,
    this.runtime,
    this.genres,
    this.directors,
    this.cast,
    this.verticalPoster,
    this.horizontalPoster,
    this.streamingOptions,
    required this.itemType,
    required this.showType,
  });

  factory MovieModel.fromJson(Map<String, dynamic> json) {
    return MovieModel(
      id: json["id"]?.toString(),
      title: json["title"],
      originalTitle: json["originalTitle"],
      overview: json["overview"],
      releaseYear: json["releaseYear"],
      rating: json["rating"],
      runtime: json["runtime"],
      genres: (json["genres"] as List<dynamic>?)
          ?.map((e) => e.toString())
          .toList(),
      directors: (json["directors"] as List<dynamic>?)
          ?.map((e) => e.toString())
          .toList(),
      cast: (json["cast"] as List<dynamic>?)?.map((e) => e.toString()).toList(),
      verticalPoster: json["imageSet"]?["verticalPoster"]?["w240"],
      horizontalPoster: json["imageSet"]?["horizontalPoster"]?["w500"],
      streamingOptions: null,
      itemType: json["itemType"] ?? "",
      showType: json["showType"] ?? "",
    );
  }

  get length => null;
}

class StreamingService {
  String? name;
  String? type;
  String? link;
  String? videoLink;
  String? quality;
  List<String>? audios;
  List<String>? subtitles;
  String? price;

  StreamingService({
    this.name,
    this.type,
    this.link,
    this.videoLink,
    this.quality,
    this.audios,
    this.subtitles,
    this.price,
  });
}
