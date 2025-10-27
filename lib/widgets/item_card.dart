// lib/widgets/item_card.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ItemCard extends StatelessWidget {
  const ItemCard({
    super.key,
    required this.dateText,
    required this.houseNo,
    required this.moo,
    required this.road,
    required this.subdistrict,
    required this.district,
    required this.province,
    required this.postalCode,
    this.isFavorited = false,
    this.onOpenMap,
    this.onToggleFavorite,
    this.onCopy,
    this.onEdit,
    this.onDelete,
  });

  final String dateText;
  final String houseNo;
  final String moo;
  final String road;
  final String subdistrict;
  final String district;
  final String province;
  final String postalCode;

  final bool isFavorited;
  final VoidCallback? onOpenMap;
  final VoidCallback? onToggleFavorite;
  final VoidCallback? onCopy;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;

    final chipStyle = t.bodyMedium?.copyWith(
      fontWeight: FontWeight.w600,
      fontSize: 15,
      color: Colors.black87,
    );
    final subtleStyle = t.bodySmall?.copyWith(
      fontSize: 13,
      color: Colors.grey[600],
    );

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ---------- ข้อมูลทั้งหมด (ขึ้นบรรทัดใหม่อัตโนมัติเมื่อจอแคบ) ----------
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                Text('บ้านเลขที่: $houseNo', style: chipStyle),
                if (moo.isNotEmpty) Text('หมู่: $moo', style: chipStyle),
                if (road.isNotEmpty) Text('ถนน: $road', style: chipStyle),
                Text('ตำบล: $subdistrict', style: chipStyle),
                Text('อำเภอ: $district', style: chipStyle),
                Text('จังหวัด: $province', style: chipStyle),
                Text('รหัสไปรษณีย์: $postalCode', style: chipStyle),
              ],
            ),
            const SizedBox(height: 6),
            Text('วันที่: $dateText', style: subtleStyle),

            const SizedBox(height: 10),
            Divider(color: Colors.grey[300], height: 1),
            const SizedBox(height: 8),

            // ---------- ปุ่มเครื่องมือ ----------
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                IconButton(
                  tooltip: 'เปิดในแผนที่',
                  icon: const Icon(Icons.map),
                  color: Colors.blue,
                  onPressed: onOpenMap,
                ),
                IconButton(
                  tooltip:
                      isFavorited ? 'เอาออกจากรายการโปรด' : 'เพิ่มรายการโปรด',
                  icon: Icon(isFavorited ? Icons.star : Icons.star_border),
                  color: Colors.amber[700],
                  onPressed: onToggleFavorite,
                ),
                IconButton(
                  tooltip: 'คัดลอกข้อมูล',
                  icon: const Icon(Icons.copy),
                  onPressed: onCopy ??
                      () async {
                        final clip = 'บ้านเลขที่: $houseNo'
                            '${moo.isNotEmpty ? ", หมู่: $moo" : ""}'
                            '${road.isNotEmpty ? ", ถนน: $road" : ""}, '
                            'ตำบล: $subdistrict, อำเภอ: $district, จังหวัด: $province, '
                            'รหัสไปรษณีย์: $postalCode, วันที่: $dateText';
                        await Clipboard.setData(ClipboardData(text: clip));
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('คัดลอกแล้ว: $clip')),
                          );
                        }
                      },
                ),
                IconButton(
                  tooltip: 'แก้ไข',
                  icon: const Icon(Icons.edit),
                  color: Colors.green[700],
                  onPressed: onEdit,
                ),
                IconButton(
                  tooltip: 'ลบ',
                  icon: const Icon(Icons.delete),
                  color: Colors.red[700],
                  onPressed: onDelete, // ถ้า null จะถูก disable อัตโนมัติ
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
