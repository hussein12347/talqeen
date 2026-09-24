class TadabourModel {
  final int? id;
  final int? suraNumber;
  final int? pageNumber;
  final int? startAya;
  final int? endAya;
  final String? type;
  final int? typeId;
  final int? number;
  final String? ayahName;
  final String? text;

  TadabourModel({
    this.id,
    this.suraNumber,
    this.pageNumber,
    this.startAya,
    this.endAya,
    this.type,
    this.typeId,
    this.number,
    this.ayahName,
    this.text,
  });

  factory TadabourModel.fromJson(Map<String, dynamic> json) {
    // Helper function to safely parse dynamic values into integers
    int? safeIntParse(dynamic value) {
      if (value == null) return null;
      if (value is int) return value;
      // If it's a string, try parsing it. If it fails (e.g., empty string), return null.
      return int.tryParse(value.toString()); 
    }

    return TadabourModel(
      id: safeIntParse(json['id']),
      suraNumber: safeIntParse(json['sura_number']),
      pageNumber: safeIntParse(json['page_number']) ?? safeIntParse(json['pageNumber']),
      startAya: safeIntParse(json['start_aya']),
      endAya: safeIntParse(json['end_aya']),
      type: json['type']?.toString(), // Safely convert to string
      typeId: safeIntParse(json['type_id']),
      number: safeIntParse(json['number']),
      ayahName: json['ayah_name']?.toString(), // Safely convert to string
      text: json['text']?.toString(), // Safely convert to string
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'sura_number': suraNumber,
      'page_number': pageNumber,
      'start_aya': startAya,
      'end_aya': endAya,
      'type': type,
      'type_id': typeId,
      'number': number,
      'ayah_name': ayahName,
      'text': text,
    };
  }
}