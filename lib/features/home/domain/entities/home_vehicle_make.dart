class HomeVehicleMake {
  const HomeVehicleMake({
    required this.id,
    required this.slug,
    required this.name,
    this.imageUrl,
  });

  final int id;
  final String slug;
  final String name;
  final String? imageUrl;

  HomeVehicleMake withImage(String? image) =>
      HomeVehicleMake(id: id, slug: slug, name: name, imageUrl: image);
}
