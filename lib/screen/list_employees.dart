import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import '../model/model_employees.dart';
import 'add_employees.dart';
import 'detail_employees.dart';
import 'edit_employees.dart'; // model employees-mu
// sesuaikan path


class ListPegawai extends StatefulWidget {
  const ListPegawai({super.key});

  @override
  State<ListPegawai> createState() => _ListPegawaiState();
}

class _ListPegawaiState extends State<ListPegawai> {
  List<Datum> _pegawaiList = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchPegawai();
  }

  Future<void> _fetchPegawai() async {
    setState(() => _isLoading = true);
    const String url = "http://192.168.43.71:8085/getEmployees.php";
    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        ModelgetEmployees model = ModelgetEmployees.fromJson(data);
        setState(() {
          _pegawaiList = model.data;
          _isLoading = false;
        });
      } else {
        throw Exception("Gagal memuat data");
      }
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Gagal memuat data: $e"), backgroundColor: Colors.red),
      );
    }
  }

  Future<void> _deletePegawai(String id) async {
    bool? confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Konfirmasi Hapus"),
        content: const Text("Apakah kamu yakin ingin menghapus pegawai ini?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Batal")),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Hapus", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      final url = Uri.parse("http://192.168.43.71:8085/deleteEmployees.php/$id");
      final response = await http.delete(url);
      final data = json.decode(response.body);

      if (data['isSuccess'] == true) {
        setState(() {
          _pegawaiList.removeWhere((pegawai) => pegawai.id == id);
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(data['message'] ?? "Pegawai berhasil dihapus"), backgroundColor: Colors.green),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(data['message'] ?? "Gagal menghapus data"), backgroundColor: Colors.red),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Terjadi kesalahan: $e"), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text("Daftar Pegawai", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.blue),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 8),
            child: IconButton(
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF2196F3), Color(0xFF1976D2)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.add, color: Colors.white, size: 20),
              ),
              onPressed: () async {
                final result = await Navigator.push(context, MaterialPageRoute(builder: (_) => const AddPegawai()));
                if (result == true) _fetchPegawai();
              },
            ),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(
        child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF2196F3))),
      )
          : _pegawaiList.isEmpty
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.people_outline_rounded, size: 80, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text("Belum ada data pegawai", style: TextStyle(fontSize: 16, color: Colors.grey[600])),
            const SizedBox(height: 8),
            Text("Tap + untuk menambahkan", style: TextStyle(fontSize: 14, color: Colors.grey[500])),
          ],
        ),
      )
          : RefreshIndicator(
        onRefresh: _fetchPegawai,
        color: const Color(0xFF2196F3),
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: _pegawaiList.length,
          itemBuilder: (context, index) {
            final item = _pegawaiList[index];
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8, offset: const Offset(0, 2))],
              ),
              child: Material(
                borderRadius: BorderRadius.circular(16),
                color: Colors.white,
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => DetailPegawai(pegawai: item)));
                  },
                  onLongPress: () {
                    if (item.id != null) _deletePegawai(item.id!);
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF2196F3), Color(0xFF1976D2)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.person_rounded, color: Colors.white, size: 24),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item.name ?? "", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF333333))),
                              const SizedBox(height: 4),
                              Text(item.role ?? "", style: TextStyle(color: Colors.grey[600], fontSize: 14)),
                              const SizedBox(height: 2),
                              Text(item.phone ?? "", style: TextStyle(color: Colors.grey[500], fontSize: 12)),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: Icon(Icons.edit_outlined, color: Colors.blue[400], size: 20),
                          onPressed: () async {
                            final result = await Navigator.push(context, MaterialPageRoute(builder: (_) => EditPegawai(pegawai: item)));
                            if (result == true) _fetchPegawai();
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
