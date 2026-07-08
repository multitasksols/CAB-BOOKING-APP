class RecentPlace {
  final String title;
  final String address;

  RecentPlace({required this.title, required this.address});

  Map<String, dynamic> toJson() => {'title': title, 'address': address};

  factory RecentPlace.fromJson(Map<String, dynamic> json) {
    return RecentPlace(title: json['title'], address: json['address']);
  }
}
