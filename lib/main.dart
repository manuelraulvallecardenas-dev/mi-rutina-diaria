import 'package:flutter/material.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mi Rutina',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.black),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF5F5F3),
      ),
      home: const HomePage(),
    );
  }
}

class Meta {
  String texto;
  bool cumplida;
  Meta(this.texto, this.cumplida);
}

class EntradaHorario {
  String actividad;
  String nota;
  EntradaHorario({this.actividad = '', this.nota = ''});
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _pagina = 0;
  final List<Meta> _metas = [];
  final Map<String, EntradaHorario> _horario = {};
  DateTime _semanaActual = DateTime.now();

  String _claveHorario(DateTime dia, int hora) =>
      '${dia.year}-${dia.month}-${dia.day}-$hora';

  DateTime _inicioSemana(DateTime d) =>
      d.subtract(Duration(days: d.weekday - 1));

  @override
  Widget build(BuildContext context) {
    final paginas = [_buildMetas(), _buildHorario()];
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F3),
      body: SafeArea(child: paginas[_pagina]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _pagina,
        onDestinationSelected: (i) => setState(() => _pagina = i),
        backgroundColor: Colors.white,
        elevation: 0,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.flag_outlined), selectedIcon: Icon(Icons.flag), label: 'Metas'),
          NavigationDestination(icon: Icon(Icons.calendar_month_outlined), selectedIcon: Icon(Icons.calendar_month), label: 'Semana'),
        ],
      ),
    );
  }

  Widget _buildMetas() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const SizedBox(height: 8),
        const Text('Mis metas', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w600)),
        const SizedBox(height: 4),
        Text('${_metas.where((m) => m.cumplida).length} de ${_metas.length} cumplidas',
            style: const TextStyle(fontSize: 14, color: Colors.grey)),
        const SizedBox(height: 20),
        if (_metas.isEmpty)
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
            child: const Center(
              child: Text('Agrega tu primera meta abajo', style: TextStyle(color: Colors.grey, fontSize: 14)),
            ),
          ),
        ..._metas.asMap().entries.map((e) => _metaCard(e.key, e.value)),
        const SizedBox(height: 16),
        _agregarMetaBtn(),
      ],
    );
  }

  Widget _metaCard(int i, Meta meta) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: GestureDetector(
          onTap: () => setState(() => meta.cumplida = !meta.cumplida),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 24, height: 24,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: meta.cumplida ? Colors.black : Colors.transparent,
              border: Border.all(color: meta.cumplida ? Colors.black : Colors.grey.shade300, width: 1.5),
            ),
            child: meta.cumplida ? const Icon(Icons.check, color: Colors.white, size: 14) : null,
          ),
        ),
        title: Text(
          meta.texto,
          style: TextStyle(
            fontSize: 15,
            color: meta.cumplida ? Colors.grey : Colors.black,
            decoration: meta.cumplida ? TextDecoration.lineThrough : null,
          ),
        ),
        trailing: IconButton(
          icon: const Icon(Icons.close, size: 18, color: Colors.grey),
          onPressed: () => setState(() => _metas.removeAt(i)),
        ),
      ),
    );
  }

  Widget _agregarMetaBtn() {
    return GestureDetector(
      onTap: () async {
        final ctrl = TextEditingController();
        await showDialog(
          context: context,
          builder: (_) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: const Text('Nueva meta'),
            content: TextField(
              controller: ctrl,
              autofocus: true,
              decoration: const InputDecoration(hintText: 'Escribe tu meta...'),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
              TextButton(
                onPressed: () {
                  if (ctrl.text.trim().isNotEmpty) {
                    setState(() => _metas.add(Meta(ctrl.text.trim(), false)));
                  }
                  Navigator.pop(context);
                },
                child: const Text('Agregar', style: TextStyle(color: Colors.black)),
              ),
            ],
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add, color: Colors.grey, size: 18),
            SizedBox(width: 8),
            Text('Agregar meta', style: TextStyle(color: Colors.grey, fontSize: 14)),
          ],
        ),
      ),
    );
  }

  Widget _buildHorario() {
    final inicio = _inicioSemana(_semanaActual);
    final dias = List.generate(7, (i) => inicio.add(Duration(days: i)));
    final nombresDias = ['Lun', 'Mar', 'Mié', 'Jue', 'Vie', 'Sáb', 'Dom'];
    final meses = ['Ene', 'Feb', 'Mar', 'Abr', 'May', 'Jun', 'Jul', 'Ago', 'Sep', 'Oct', 'Nov', 'Dic'];
    final hoy = DateTime.now();
    int semanaAnio = ((inicio.difference(DateTime(inicio.year, 1, 1)).inDays) / 7).ceil() + 1;

    final diaSeleccionado = dias.firstWhere(
      (d) => d.day == _semanaActual.day && d.month == _semanaActual.month && d.year == _semanaActual.year,
      orElse: () => dias[0],
    );

    return Column(
      children: [
        Container(
          color: Colors.white,
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left),
                    onPressed: () => setState(() => _semanaActual = _semanaActual.subtract(const Duration(days: 7))),
                  ),
                  Column(
                    children: [
                      Text('Semana $semanaAnio', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                      Text(
                        '${meses[inicio.month - 1]} ${inicio.day} — ${meses[dias.last.month - 1]} ${dias.last.day}, ${inicio.year}',
                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.chevron_right),
                    onPressed: () => setState(() => _semanaActual = _semanaActual.add(const Duration(days: 7))),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: List.generate(7, (i) {
                  final dia = dias[i];
                  final esHoy = dia.day == hoy.day && dia.month == hoy.month && dia.year == hoy.year;
                  final esSeleccionado = dia.day == _semanaActual.day && dia.month == _semanaActual.month;
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _semanaActual = dia),
                      child: Column(
                        children: [
                          Text(nombresDias[i], style: TextStyle(fontSize: 11, color: esSeleccionado ? Colors.black : Colors.grey)),
                          const SizedBox(height: 4),
                          Container(
                            width: 32, height: 32,
                            decoration: BoxDecoration(
                              color: esHoy ? Colors.black : (esSeleccionado ? Colors.grey.shade200 : Colors.transparent),
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Text('${dia.day}',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                    color: esHoy ? Colors.white : Colors.black,
                                  )),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: 24,
            itemBuilder: (context, hora) {
              final clave = _claveHorario(diaSeleccionado, hora);
              final entrada = _horario[clave] ?? EntradaHorario();
              final tieneContenido = entrada.actividad.isNotEmpty || entrada.nota.isNotEmpty;

              return GestureDetector(
                onTap: () => _editarHora(diaSeleccionado, hora, clave, entrada),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: tieneContenido ? Colors.white : Colors.transparent,
                    borderRadius: BorderRadius.circular(14),
                    border: tieneContenido ? null : Border.all(color: Colors.grey.shade200),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 44,
                        child: Text('${hora.toString().padLeft(2, '0')}:00',
                            style: TextStyle(fontSize: 12, color: tieneContenido ? Colors.black : Colors.grey.shade400)),
                      ),
                      if (tieneContenido) ...[
                        Container(width: 3, height: 40, decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(99))),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (entrada.actividad.isNotEmpty)
                                Text(entrada.actividad, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                              if (entrada.nota.isNotEmpty)
                                Text(entrada.nota, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                            ],
                          ),
                        ),
                      ] else
                        Text('Toca para agregar', style: TextStyle(fontSize: 12, color: Colors.grey.shade300)),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  void _editarHora(DateTime dia, int hora, String clave, EntradaHorario entrada) async {
    final ctrlAct = TextEditingController(text: entrada.actividad);
    final ctrlNota = TextEditingController(text: entrada.nota);
    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('${hora.toString().padLeft(2, '0')}:00 — ${dia.day}/${dia.month}/${dia.year}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: ctrlAct, decoration: const InputDecoration(labelText: 'Actividad', hintText: 'Ej: Ejercicio...')),
            const SizedBox(height: 12),
            TextField(controller: ctrlNota, decoration: const InputDecoration(labelText: 'Nota', hintText: 'Ej: Recordar...'), maxLines: 2),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () { setState(() => _horario.remove(clave)); Navigator.pop(context); },
            child: const Text('Borrar', style: TextStyle(color: Colors.red)),
          ),
          TextButton(
            onPressed: () {
              setState(() => _horario[clave] = EntradaHorario(actividad: ctrlAct.text.trim(), nota: ctrlNota.text.trim()));
              Navigator.pop(context);
            },
            child: const Text('Guardar', style: TextStyle(color: Colors.black)),
          ),
        ],
      ),
    );
  }
}