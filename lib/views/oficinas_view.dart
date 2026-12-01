import 'package:flutter/material.dart';

class OficinasView extends StatelessWidget {
  const OficinasView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Directorio de Oficinas y Contactos'),
        backgroundColor: const Color(0xFF0D47A1),
      ),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: const [
          Card(
            elevation: 2,
            child: ListTile(
              leading: Icon(Icons.person, color: Color(0xFF0D47A1), size: 36),
              title: Text("Dirección General", style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(
                "Responsable: Gladys Urbina\n📞 Teléfono / Celular: 912345678\n⏰ Horario: Lun - Vie (8:00 AM - 5:00 PM)",
              ),
              isThreeLine: true,
            ),
          ),
          SizedBox(height: 8),
          Card(
            elevation: 2,
            child: ListTile(
              leading: Icon(Icons.monetization_on, color: Color(0xFF0D47A1), size: 36),
              title: Text("Tesorería / Unidad Administrativa", style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(
                "Responsable: Esperanza\n📞 Teléfono / Celular: 912345678\n💳 Cuenta BN (TUPA): 00681002898\n⏰ Horario: Lun - Vie (8:00 AM - 3:00 PM)",
              ),
              isThreeLine: true,
            ),
          ),
          SizedBox(height: 8),
          Card(
            elevation: 2,
            child: ListTile(
              leading: Icon(Icons.school, color: Color(0xFF0D47A1), size: 36),
              title: Text("Secretaría Académica", style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(
                "Responsable: Nelly Añazco\n📞 Teléfono / Celular: 912345678\n📧 Correo: mesadepartes@istplucianocastillo.com\n⏰ Horario: Lun - Vie (8:00 AM - 5:00 PM)",
              ),
              isThreeLine: true,
            ),
          ),
        ],
      ),
    );
  }
}
