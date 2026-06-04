
class Group {
  final int id;
  final String name;
  final String avatar;
  final List<int> members; // ids des contacts

  Group({
    required this.id,
    required this.name,
    required this.avatar,
    required this.members,
  });
}
