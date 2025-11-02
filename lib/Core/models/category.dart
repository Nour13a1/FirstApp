
class Category {
  final int id;
  final String name;
  final String? image;
  final String? slug;

  Category({
    required this.id,
    required this.name,
    this.image,
    this.slug,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] ?? 0,
      name: json['name'] ?? json['title'] ?? json['category_name'] ?? 'Unnamed',
      image: json['image'] ?? json['image_url'] ?? json['icon'],
      slug: json['slug'] ?? json['category_slug'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'image': image,
      'slug': slug,
    };
  }
}