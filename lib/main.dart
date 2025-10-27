// จุดเริ่มต้นของแอป: กำหนด Provider, ธีม และหน้าแรก
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/address_provider.dart';
import 'screens/address_list_screen.dart';

void main() {
  WidgetsFlutterBinding
      .ensureInitialized(); // เผื่อมี async ก่อน runApp ในอนาคต
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
// ลงทะเบียน AddressProvider ระดับแอป
        ChangeNotifierProvider(create: (_) => AddressProvider()),
      ],
      child: MaterialApp(
        title: 'Map Projection Address',
        theme: ThemeData(
          useMaterial3: true,
          colorSchemeSeed: Colors.indigo,
          fontFamily: 'Kodchasan',
        ),

        debugShowCheckedModeBanner: false,
        home:
            const AddressListScreen(), // หน้าแรกคือรายการที่อยู่ // หน้าแรกคือรายการที่อยู่
      ),
    );
  }
}
