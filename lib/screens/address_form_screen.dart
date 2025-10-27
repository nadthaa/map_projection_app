import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/map_address.dart';
import '../providers/address_provider.dart';
import '../utils/thai_provinces.dart';

/// หน้าฟอร์ม เพิ่ม/แก้ไข ข้อมูลที่อยู่
/// - เพิ่มฟิลด์ "หมู่" และ "ถนน" (ไม่บังคับกรอก)
/// - จังหวัด: ใช้ Autocomplete พิมพ์ค้นหาแล้วเลือกจากลิสต์ได้
class AddressFormScreen extends StatefulWidget {
  final MapAddress? editTarget; // ถ้ามีค่า => โหมดแก้ไข
  const AddressFormScreen({super.key, this.editTarget});

  @override
  State<AddressFormScreen> createState() => _AddressFormScreenState();
}

class _AddressFormScreenState extends State<AddressFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController houseCtrl;
  late final TextEditingController subCtrl;
  late final TextEditingController distCtrl;
  late final TextEditingController postCtrl;

  // 🆕 optional
  late final TextEditingController mooCtrl; // หมู่
  late final TextEditingController roadCtrl; // ถนน

  // จังหวัด (Autocomplete)
  String? provinceValue;
  final TextEditingController _provinceCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    final t = widget.editTarget;

    houseCtrl = TextEditingController(text: t?.houseNumber ?? '');
    subCtrl = TextEditingController(text: t?.subDistrict ?? '');
    distCtrl = TextEditingController(text: t?.district ?? '');
    postCtrl = TextEditingController(text: t?.postalCode ?? '');

    mooCtrl = TextEditingController(text: t?.moo ?? '');
    roadCtrl = TextEditingController(text: t?.road ?? '');

    provinceValue = t?.province;
    _provinceCtrl.text = provinceValue ?? '';
  }

  @override
  void dispose() {
    houseCtrl.dispose();
    subCtrl.dispose();
    distCtrl.dispose();
    postCtrl.dispose();
    mooCtrl.dispose();
    roadCtrl.dispose();
    _provinceCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.editTarget != null;

    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'แก้ไขที่อยู่' : 'เพิ่มที่อยู่ใหม่')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: houseCtrl,
              decoration: const InputDecoration(labelText: 'บ้านเลขที่'),
              validator: (v) =>
                  (v == null || v.isEmpty) ? 'กรอกบ้านเลขที่' : null,
              textInputAction: TextInputAction.next,
            ),

            // 🆕 หมู่ (ไม่บังคับ)
            TextFormField(
              controller: mooCtrl,
              decoration: const InputDecoration(labelText: 'หมู่ (ไม่บังคับ)'),
              textInputAction: TextInputAction.next,
            ),

            // 🆕 ถนน (ไม่บังคับ)
            TextFormField(
              controller: roadCtrl,
              decoration: const InputDecoration(labelText: 'ถนน (ไม่บังคับ)'),
              textInputAction: TextInputAction.next,
            ),

            TextFormField(
              controller: subCtrl,
              decoration: const InputDecoration(labelText: 'ตำบล'),
              validator: (v) => (v == null || v.isEmpty) ? 'กรอกตำบล' : null,
              textInputAction: TextInputAction.next,
            ),
            TextFormField(
              controller: distCtrl,
              decoration: const InputDecoration(labelText: 'อำเภอ'),
              validator: (v) => (v == null || v.isEmpty) ? 'กรอกอำเภอ' : null,
              textInputAction: TextInputAction.next,
            ),

            // จังหวัด: Autocomplete พิมพ์ค้นหา/เลือกจากลิสต์
            Autocomplete<String>(
              optionsBuilder: (TextEditingValue tv) {
                final q = tv.text.trim();
                if (q.isEmpty) return thaiProvinces;
                return thaiProvinces.where(
                  (p) => p.toLowerCase().contains(q.toLowerCase()),
                );
              },
              onSelected: (sel) {
                provinceValue = sel;
                _provinceCtrl.text = sel;
              },
              fieldViewBuilder:
                  (context, controller, focusNode, onFieldSubmitted) {
                controller.text = _provinceCtrl.text;
                controller.selection = _provinceCtrl.selection;
                controller.addListener(() {
                  _provinceCtrl.text = controller.text;
                  provinceValue = controller.text;
                });
                return TextFormField(
                  controller: controller,
                  focusNode: focusNode,
                  decoration: const InputDecoration(
                      labelText: 'จังหวัด (พิมพ์เพื่อค้นหา/เลือก)'),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'กรุณาระบุจังหวัด'
                      : null,
                );
              },
            ),

            const SizedBox(height: 8),
            TextFormField(
              controller: postCtrl,
              decoration: const InputDecoration(labelText: 'รหัสไปรษณีย์'),
              keyboardType: TextInputType.number,
              validator: (v) =>
                  (v == null || v.length != 5) ? 'ใส่ 5 หลัก' : null,
              textInputAction: TextInputAction.done,
            ),

            const SizedBox(height: 24),
            FilledButton.icon(
              icon: Icon(isEdit ? Icons.save : Icons.add),
              label: Text(isEdit ? 'บันทึก' : 'เพิ่ม'),
              onPressed: () async {
                if (!_formKey.currentState!.validate()) return;

                final a = MapAddress(
                  id: widget.editTarget?.id,
                  houseNumber: houseCtrl.text.trim(),
                  subDistrict: subCtrl.text.trim(),
                  district: distCtrl.text.trim(),
                  province: (_provinceCtrl.text).trim(),
                  postalCode: postCtrl.text.trim(),
                  isFavorite: widget.editTarget?.isFavorite ?? false,
                  moo: mooCtrl.text.trim().isEmpty ? null : mooCtrl.text.trim(),
                  road: roadCtrl.text.trim().isEmpty
                      ? null
                      : roadCtrl.text.trim(),
                );

                final provider = context.read<AddressProvider>();
                if (isEdit) {
                  await provider.update(a);
                } else {
                  await provider.insert(a);
                }
                if (context.mounted) Navigator.pop(context);
              },
            )
          ],
        ),
      ),
    );
  }
}
