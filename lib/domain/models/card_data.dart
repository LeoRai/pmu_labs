class CardData {
  final String text;
  final String descriptionText;
  final String? imageUrl;
  final String origin;
  final String lifeSpan;
  final String weight;
  final String temperament;

  const CardData(
      this.text, {
        required this.descriptionText,
        required this.origin,
        required this.lifeSpan,
        required this.weight,
        required this.temperament,
        this.imageUrl,
      });
}