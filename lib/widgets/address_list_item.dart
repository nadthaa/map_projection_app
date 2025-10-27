import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/map_address.dart';

class AddressListItem extends StatelessWidget {
  final MapAddress address;
  final VoidCallback? onLongPress;
  final VoidCallback? onFavoriteToggle;
  final VoidCallback? onCopy;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const AddressListItem({
    super.key,
    required this.address,
    this.onLongPress,
    this.onFavoriteToggle,
    this.onCopy,
    this.onEdit,
    this.onDelete,
  });

  String _fullAddressLine(MapAddress a) {
    final parts = <String>[];
    parts.add(a.houseNumber);
    if ((a.moo ?? '').isNotEmpty) parts.add('หมู่ ${a.moo}');
    if ((a.road ?? '').isNotEmpty) parts.add('ถนน ${a.road}');
    parts.addAll([
      'ต.${a.subDistrict}',
      'อ.${a.district}',
      'จ.${a.province}',
      a.postalCode
    ]);
    return parts.join(' ');
  }

  Future<void> _openInMaps() async {
    final url = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(_fullAddressLine(address))}',
    );
    await launchUrl(url, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final df = DateFormat('yyyy-MM-dd HH:mm:ss.SSS');
    final dateText = df.format(address.updatedAt);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onLongPress: onLongPress,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // บรรทัดรายละเอียด
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                        text: 'บ้านเลขที่: ${address.houseNumber}',
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                    if ((address.moo ?? '').isNotEmpty)
                      const TextSpan(text: '  '),
                    if ((address.moo ?? '').isNotEmpty)
                      TextSpan(text: 'หมู่: ${address.moo}'),
                  ],
                ),
              ),
              if ((address.road ?? '').isNotEmpty) Text('ถนน: ${address.road}'),
              Text('ตำบล: ${address.subDistrict}  อำเภอ: ${address.district}'),
              Text(
                  'จังหวัด: ${address.province}  รหัสไปรษณีย์: ${address.postalCode}',
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              Text('วันที่: $dateText',
                  style: const TextStyle(fontSize: 12, color: Colors.black54)),
              const SizedBox(height: 8),
              const Divider(height: 16),

              // แถวไอคอน
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  IconButton(
                    tooltip: 'เปิดใน Maps',
                    icon: const Icon(Icons.map),
                    color: Colors.indigo,
                    onPressed: _openInMaps,
                  ),
                  IconButton(
                    tooltip:
                        address.isFavorite ? 'เอาออกจากโปรด' : 'ปักเป็นโปรด',
                    icon: Icon(
                        address.isFavorite ? Icons.star : Icons.star_border),
                    color: Colors.amber,
                    onPressed: onFavoriteToggle,
                  ),
                  IconButton(
                    tooltip: 'คัดลอก',
                    icon: const Icon(Icons.copy),
                    color: Colors.blueGrey,
                    onPressed: onCopy,
                  ),
                  IconButton(
                    tooltip: 'แก้ไข',
                    icon: const Icon(Icons.edit),
                    color: Colors.green,
                    onPressed: onEdit,
                  ),
                  IconButton(
                    tooltip: 'ลบ',
                    icon: const Icon(Icons.delete),
                    color: Colors.red,
                    onPressed: onDelete,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
