enum MapLayerType {
  precipitation('precipitation_new', 'Curah Hujan'),
  clouds('clouds_new', 'Awan'),
  temp('temp_new', 'Suhu'),
  wind('wind_new', 'Angin');

  final String code;
  final String label;
  const MapLayerType(this.code, this.label);
}
