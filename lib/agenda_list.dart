import 'package:flutter/material.dart';
import 'toy_story_theme.dart';
import 'agenda.dart';
import 'agenda_form.dart';
import 'agenda_service.dart';

class AgendaList extends StatefulWidget {
  const AgendaList({super.key});

  @override
  State<AgendaList> createState() => _AgendaListState();
}

class _AgendaListState extends State<AgendaList> {
  final _service = AgendaService();
  late Future<List<Agenda>> _agendaList;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  void _refresh() {
    setState(() {
      _agendaList = _service.getAll();
    });
  }

  void _delete(int id) async {
    await _service.delete(id);
    // Show a notification after successful deletion.
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Agenda berhasil dihapus')),
    );
    _refresh();
  }

  void _useSampleData() {
    setState(() {
      _agendaList = Future.value([
        Agenda(id: 1, judul: 'Contoh: Nonton Toy Story', keterangan: 'Tonton film bareng keluarga'),
        Agenda(id: 2, judul: 'Contoh: Beli tiket', keterangan: 'Beli tiket bioskop sebelum Jumat'),
      ]);
    });
  }

  @override
  Widget build(BuildContext context) {
    return ToyStoryBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: const Text('Agenda')),
        body: FutureBuilder<List<Agenda>>(
          future: _agendaList,
          builder: (context, snapshot) {
            if (snapshot.hasData) {
              final data = snapshot.data!;
              return ListView.builder(
                itemCount: data.length,
                itemBuilder: (_, i) {
                  final item = data[i];
                  return Card(
                    color: Colors.white.withOpacity(0.9),
                    margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: ListTile(
                      title: Text(item.judul, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(item.keterangan),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit),
                            onPressed: () async {
                              final result = await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => AgendaForm(agenda: item),
                                ),
                              );
                              if (result == 'saved') {
                                _refresh();
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Agenda berhasil disimpan')),
                                );
                              } else if (result == true) {
                                _refresh();
                              }
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete),
                            onPressed: () {
                              showDialog(
                                context: context,
                                builder: (BuildContext context) {
                                  return AlertDialog(
                                    title: const Text('Konfirmasi Hapus'),
                                    content: const Text('Apakah anda ingin menghapus agenda ini?'),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Navigator.pop(context),
                                        child: const Text('Tidak'),
                                      ),
                                      TextButton(
                                        onPressed: () {
                                          Navigator.pop(context);
                                          _delete(item.id!);
                                        },
                                        child: const Text('Ya'),
                                      ),
                                    ],
                                  );
                                },
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            }
            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Gagal memuat data:\n${snapshot.error}', textAlign: TextAlign.center),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: _refresh,
                        child: const Text('Coba lagi'),
                      ),
                      TextButton(
                        onPressed: _useSampleData,
                        child: const Text('Gunakan data contoh'),
                      ),
                    ],
                  ),
                ),
              );
            }
            return const Center(child: CircularProgressIndicator());
          },
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () async {
            final result = await Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AgendaForm()),
            );
            if (result == 'saved') {
              _refresh();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Agenda berhasil disimpan')),
              );
            } else if (result == true) {
              _refresh();
            }
          },
          child: const Icon(Icons.add),
        ),
      ),
    );
  }
}
                