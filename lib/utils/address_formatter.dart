// ฟังก์ชันช่วยรวมฟิลด์ต่าง ๆ ให้กลายเป็นที่อยู่แบบบรรทัดเดียว
String formatFullAddress({
  required String houseNumber,
  required String subDistrict,
  required String district,
  required String province,
  required String postalCode,
}) =>
    '$houseNumber ต.$subDistrict อ.$district จ.$province $postalCode';
