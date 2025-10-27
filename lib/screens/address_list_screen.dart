import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../providers/address_provider.dart';
import '../widgets/address_list_item.dart';
import '../screens/address_form_screen.dart';

class AddressListScreen extends StatefulWidget {
  const AddressListScreen({super.key});

  @override
  State<AddressListScreen> createState() => _AddressListScreenState();
}

class _AddressListScreenState extends State<AddressListScreen> {
  String _query = '';
  bool _showFavOnly = false; // กด ⭐ เพื่อโชว์เฉพาะรายการโปรด

  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<AddressProvider>().fetchAll());
  }

  Future<void> _onRefresh() async {
    await context.read<AddressProvider>().fetchAll();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AddressProvider>(
      builder: (context, p, _) {
        // เริ่มจากทั้งหมด -> กรองโปรด -> กรองคำค้น
        var base = _showFavOnly
            ? p.items.where((e) => e.isFavorite).toList()
            : p.items;

        final filtered = base.where((a) {
          if (_query.isEmpty) return true;
          final q = _query.toLowerCase();
          return a.houseNumber.toLowerCase().contains(q) ||
              (a.moo ?? '').toLowerCase().contains(q) ||
              (a.road ?? '').toLowerCase().contains(q) ||
              a.subDistrict.toLowerCase().contains(q) ||
              a.district.toLowerCase().contains(q) ||
              a.province.toLowerCase().contains(q) ||
              a.postalCode.toLowerCase().contains(q);
        }).toList();

        return Scaffold(
          appBar: AppBar(
            title: const Text('รายการที่อยู่'),
            actions: [
              IconButton(
                tooltip: _showFavOnly
                    ? 'กำลังแสดงเฉพาะรายการโปรด'
                    : 'แสดงเฉพาะรายการโปรด',
                icon: Icon(_showFavOnly ? Icons.star : Icons.star_border),
                onPressed: () => setState(() => _showFavOnly = !_showFavOnly),
              ),
            ],
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(56),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: TextField(
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search),
                    hintText:
                        'ค้นหา... (ตำบล / อำเภอ / จังหวัด / รหัสไปรษณีย์ / บ้านเลขที่)',
                    filled: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    isDense: true,
                  ),
                  onChanged: (v) => setState(() => _query = v.trim()),
                ),
              ),
            ),
          ),
          body: RefreshIndicator(
            onRefresh: _onRefresh,
            child: filtered.isEmpty
                ? ListView(
                    children: [
                      const SizedBox(height: 140),
                      Icon(_showFavOnly ? Icons.star : Icons.location_on,
                          size: 48, color: Colors.black26),
                      const SizedBox(height: 12),
                      Center(
                        child: Text(
                          _showFavOnly
                              ? 'ยังไม่มีรายการโปรด'
                              : 'ยังไม่มีรายการที่อยู่\nกดปุ่มด้านล่างเพื่อเพิ่มรายการแรก',
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  )
                : ListView.separated(
                    padding: const EdgeInsets.only(bottom: 96),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 4),
                    itemBuilder: (context, index) {
                      final a = filtered[index];
                      return AddressListItem(
                        address: a,
                        onLongPress: () {}, // ไม่ใช้โหมดเลือกหลายรายการ
                        onFavoriteToggle: () => p.toggleFavorite(a),
                        onCopy: () {
                          final parts = <String>[
                            'บ้านเลขที่: ${a.houseNumber}',
                            if ((a.moo ?? '').isNotEmpty) 'หมู่: ${a.moo}',
                            if ((a.road ?? '').isNotEmpty) 'ถนน: ${a.road}',
                            'ตำบล: ${a.subDistrict}',
                            'อำเภอ: ${a.district}',
                            'จังหวัด: ${a.province}',
                            'รหัสไปรษณีย์: ${a.postalCode}',
                          ];
                          Clipboard.setData(
                              ClipboardData(text: parts.join('  ')));
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('คัดลอกที่อยู่แล้ว')),
                          );
                        },
                        onEdit: () async {
                          await Navigator.of(context).push(
                            MaterialPageRoute(
                                builder: (_) =>
                                    AddressFormScreen(editTarget: a)),
                          );
                        },
                        onDelete: () async {
                          final ok = await showDialog<bool>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: const Text('ลบรายการนี้?'),
                              actions: [
                                TextButton(
                                    onPressed: () => Navigator.pop(ctx, false),
                                    child: const Text('ยกเลิก')),
                                FilledButton(
                                    onPressed: () => Navigator.pop(ctx, true),
                                    child: const Text('ลบ')),
                              ],
                            ),
                          );
                          if (ok == true) {
                            await context.read<AddressProvider>().delete(a.id!);
                          }
                        },
                      );
                    },
                  ),
          ),
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: FilledButton.icon(
                  onPressed: () async {
                    await Navigator.of(context).push(
                      MaterialPageRoute(
                          builder: (_) => const AddressFormScreen()),
                    );
                  },
                  icon: const Icon(Icons.add, size: 24),
                  label: const Text('เพิ่มที่อยู่',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                  style: FilledButton.styleFrom(
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
