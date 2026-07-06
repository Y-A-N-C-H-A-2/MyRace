class ConnectedApp {
  final String id;
  final String name;
  final String icon;
  final String tileColor;
  final String meta;
  final bool connected;
  final bool toggleable;

  const ConnectedApp({
    required this.id,
    required this.name,
    required this.icon,
    required this.tileColor,
    required this.meta,
    required this.connected,
    required this.toggleable,
  });

  factory ConnectedApp.fromJson(Map<String, dynamic> json) => ConnectedApp(
        id: json['id'] as String,
        name: json['name'] as String,
        icon: json['icon'] as String,
        tileColor: json['tileColor'] as String,
        meta: json['meta'] as String,
        connected: json['connected'] as bool,
        toggleable: json['toggleable'] as bool,
      );

  ConnectedApp copyWith({bool? connected}) => ConnectedApp(
        id: id,
        name: name,
        icon: icon,
        tileColor: tileColor,
        meta: meta,
        connected: connected ?? this.connected,
        toggleable: toggleable,
      );
}
