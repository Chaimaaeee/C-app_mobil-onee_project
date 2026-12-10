// Petits outils pour afficher les dates : 08/07/2026 et 08/07/2026 · 08:45
String _deux(int n) => n.toString().padLeft(2, '0');

String fmtDate(DateTime d) => '${_deux(d.day)}/${_deux(d.month)}/${d.year}';

String fmtDateTime(DateTime d) =>
    '${fmtDate(d)} · ${_deux(d.hour)}:${_deux(d.minute)}';

// Initiales d'un nom : "Hicham Amraoui" -> "HA"
String initialsOf(String nom) {
  final mots = nom.trim().split(' ').where((m) => m.isNotEmpty).toList();
  if (mots.isEmpty) return '?';
  if (mots.length == 1) return mots[0][0].toUpperCase();
  return (mots[0][0] + mots[1][0]).toUpperCase();
}