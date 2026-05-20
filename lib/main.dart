import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.indigo, useMaterial3: true),
      home: const VehicleSearchScreen(),
    );
  }
}

class VehicleSearchScreen extends StatefulWidget {
  const VehicleSearchScreen({super.key});
  @override
  State<VehicleSearchScreen> createState() => _VehicleSearchScreenState();
}

class _VehicleSearchScreenState extends State<VehicleSearchScreen> {
  // 컨트롤러 선언
  final _nameController = TextEditingController();
  final _carController = TextEditingController();
  final _phoneController = TextEditingController();
  final _roomController = TextEditingController();

  List<dynamic> _searchResults = [];
  bool _isLoading = false;

  Future<void> _search() async {
    setState(() => _isLoading = true);
    FocusScope.of(context).unfocus(); // 키보드 닫기

    try {
      print("📡 n8n 실서비스 웹훅 주소 연결 중...");
      final url = Uri.parse(
          'https://n8n-production-01e0.up.railway.app/webhook/search-vehicle');

      final response = await http
          .post(
            url,
            headers: {"Content-Type": "application/json"},
            body: jsonEncode({
              "name": _nameController.text.trim(),
              "car": _carController.text.trim(),
              "phone": _phoneController.text.trim(),
              "room": _roomController.text.trim(),
            }),
          )
          .timeout(const Duration(seconds: 30)); // 💡 타임아웃을 30초로 늘렸어 오빠!

      print("✅ 응답 코드: ${response.statusCode}");
      print("📦 응답 내용: ${response.body}");

      if (response.statusCode == 200) {
        if (response.body.isNotEmpty) {
          final decodedData = jsonDecode(response.body);
          print("🧠 디코딩된 데이터 타입: ${decodedData.runtimeType}");

          setState(() {
            if (decodedData is List && decodedData.isNotEmpty) {
              final firstItem = decodedData[0];
              if (firstItem is Map && firstItem.containsKey('data')) {
                _searchResults = firstItem['data'];
              } else {
                _searchResults = decodedData;
              }
            } else if (decodedData is Map) {
              if (decodedData.containsKey('data')) {
                _searchResults = decodedData['data'];
              } else {
                _searchResults = [decodedData];
              }
            } else {
              _searchResults = [];
            }
          });

          if (_searchResults.isEmpty) {
            ScaffoldMessenger.of(context)
                .showSnackBar(const SnackBar(content: Text("검색 결과가 비어 있습니다.")));
          }
        } else {
          ScaffoldMessenger.of(context)
              .showSnackBar(const SnackBar(content: Text("서버에서 빈 응답을 보냈습니다.")));
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text("서버 에러 (${response.statusCode}): ${response.body}")));
      }
    } catch (e) {
      print("❌ 에러 발생: $e");
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("연결 에러: $e")));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("차량 통합 검색 (v2.0)",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.indigo,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Card(
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    children: [
                      TextField(
                          controller: _nameController,
                          decoration: const InputDecoration(
                              labelText: "성명", prefixIcon: Icon(Icons.person))),
                      TextField(
                          controller: _carController,
                          decoration: const InputDecoration(
                              labelText: "차량번호 (뒷4자리)",
                              prefixIcon: Icon(Icons.directions_car))),
                      TextField(
                          controller: _phoneController,
                          decoration: const InputDecoration(
                              labelText: "전화번호 (뒷자리)",
                              prefixIcon: Icon(Icons.phone))),
                      TextField(
                          controller: _roomController,
                          decoration: const InputDecoration(
                              labelText: "동-호수 (예: 107-2001)",
                              prefixIcon: Icon(Icons.home))),
                      const SizedBox(height: 15),
                      ElevatedButton(
                        onPressed: _search,
                        style: ElevatedButton.styleFrom(
                            minimumSize: const Size(double.infinity, 50),
                            backgroundColor: Colors.indigo,
                            foregroundColor: Colors.white),
                        child: const Text("통합 검색 실행",
                            style: TextStyle(fontSize: 18)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (_searchResults.isNotEmpty)
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("검색 결과: ${_searchResults.length}건",
                        style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: Colors.indigo)),
                    const Text("💡 내용을 꾹 누르면 복사 가능",
                        style: TextStyle(fontSize: 12, color: Colors.grey)),
                  ],
                ),
              ),
            SelectionArea(
              child: ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _searchResults.length,
                itemBuilder: (context, index) {
                  final item = _searchResults[index];
                  return Card(
                    margin:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const CircleAvatar(
                                backgroundColor: Colors.indigo,
                                child: Icon(Icons.directions_car,
                                    color: Colors.white),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: SelectableText(
                                  "${item['car'] ?? '번호없음'} (${item['model'] ?? '차종없음'})",
                                  style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.indigo),
                                ),
                              ),
                            ],
                          ),
                          const Divider(height: 20),
                          _buildResultRow(Icons.person, "성명", item['name']),
                          _buildResultRow(Icons.phone, "연락처", item['phone']),
                          _buildResultRow(Icons.home, "동호수", item['room']),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            if (_isLoading)
              const Padding(
                  padding: EdgeInsets.all(20),
                  child: CircularProgressIndicator()),
          ],
        ),
      ),
    );
  }

  Widget _buildResultRow(IconData icon, String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.indigo.withOpacity(0.7)),
          const SizedBox(width: 8),
          Text("$label: ",
              style: const TextStyle(
                  fontWeight: FontWeight.bold, color: Colors.grey)),
          Expanded(
            child: SelectableText(
              "${value ?? '정보없음'}",
              style: const TextStyle(fontSize: 15),
            ),
          ),
        ],
      ),
    );
  }
}

// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import 'dart:convert';

// void main() => runApp(const MyApp());

// class MyApp extends StatelessWidget {
//   const MyApp({super.key});
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       debugShowCheckedModeBanner: false,
//       theme: ThemeData(primarySwatch: Colors.indigo, useMaterial3: true),
//       home: const VehicleSearchScreen(),
//     );
//   }
// }

// class VehicleSearchScreen extends StatefulWidget {
//   const VehicleSearchScreen({super.key});
//   @override
//   State<VehicleSearchScreen> createState() => _VehicleSearchScreenState();
// }

// class _VehicleSearchScreenState extends State<VehicleSearchScreen> {
//   // 컨트롤러 선언
//   final _nameController = TextEditingController();
//   final _carController = TextEditingController();
//   final _phoneController = TextEditingController();
//   final _roomController = TextEditingController();

//   List<dynamic> _searchResults = [];
//   bool _isLoading = false;

//   Future<void> _search() async {
//     setState(() => _isLoading = true);
//     FocusScope.of(context).unfocus(); // 키보드 닫기

//     try {
//       print("📡 n8n 실서비스 웹훅 주소 연결 중...");
//       final url = Uri.parse(
//           'https://n8n-production-01e0.up.railway.app/webhook/search-vehicle');

//       final response = await http
//           .post(
//             url,
//             headers: {"Content-Type": "application/json"},
//             body: jsonEncode({
//               "name": _nameController.text.trim(),
//               "car": _carController.text.trim(),
//               "phone": _phoneController.text.trim(),
//               "room": _roomController.text.trim(),
//             }),
//           )
//           .timeout(const Duration(seconds: 10));

//       print("✅ 응답 코드: ${response.statusCode}");
//       print("📦 응답 내용: ${response.body}");

//       if (response.statusCode == 200) {
//         if (response.body.isNotEmpty) {
//           final decodedData = jsonDecode(response.body);
//           print("🧠 디코딩된 데이터 타입: ${decodedData.runtimeType}");

//           setState(() {
//             if (decodedData is List && decodedData.isNotEmpty) {
//               final firstItem = decodedData[0];
//               if (firstItem is Map && firstItem.containsKey('data')) {
//                 _searchResults = firstItem['data'];
//               } else {
//                 _searchResults = decodedData;
//               }
//             } else if (decodedData is Map) {
//               if (decodedData.containsKey('data')) {
//                 _searchResults = decodedData['data'];
//               } else {
//                 _searchResults = [decodedData];
//               }
//             } else {
//               _searchResults = [];
//             }
//           });

//           if (_searchResults.isEmpty) {
//             ScaffoldMessenger.of(context)
//                 .showSnackBar(const SnackBar(content: Text("검색 결과가 비어 있습니다.")));
//           }
//         } else {
//           ScaffoldMessenger.of(context)
//               .showSnackBar(const SnackBar(content: Text("서버에서 빈 응답을 보냈습니다.")));
//         }
//       } else {
//         ScaffoldMessenger.of(context).showSnackBar(SnackBar(
//             content: Text("서버 에러 (${response.statusCode}): ${response.body}")));
//       }
//     } catch (e) {
//       print("❌ 에러 발생: $e");
//       ScaffoldMessenger.of(context)
//           .showSnackBar(SnackBar(content: Text("연결 에러: $e")));
//     } finally {
//       setState(() => _isLoading = false);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("차량 통합 검색 (v2.0)",
//             style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
//         backgroundColor: Colors.indigo,
//         centerTitle: true,
//       ),
//       body: SingleChildScrollView(
//         child: Column(
//           children: [
//             Padding(
//               padding: const EdgeInsets.all(16.0),
//               child: Card(
//                 elevation: 4,
//                 child: Padding(
//                   padding: const EdgeInsets.all(12.0),
//                   child: Column(
//                     children: [
//                       TextField(
//                           controller: _nameController,
//                           decoration: const InputDecoration(
//                               labelText: "성명", prefixIcon: Icon(Icons.person))),
//                       TextField(
//                           controller: _carController,
//                           decoration: const InputDecoration(
//                               labelText: "차량번호 (뒷4자리)",
//                               prefixIcon: Icon(Icons.directions_car))),
//                       TextField(
//                           controller: _phoneController,
//                           decoration: const InputDecoration(
//                               labelText: "전화번호 (뒷자리)",
//                               prefixIcon: Icon(Icons.phone))),
//                       TextField(
//                           controller: _roomController,
//                           decoration: const InputDecoration(
//                               labelText: "동-호수 (예: 107-2001)",
//                               prefixIcon: Icon(Icons.home))),
//                       const SizedBox(height: 15),
//                       ElevatedButton(
//                         onPressed: _search,
//                         style: ElevatedButton.styleFrom(
//                             minimumSize: const Size(double.infinity, 50),
//                             backgroundColor: Colors.indigo,
//                             foregroundColor: Colors.white),
//                         child: const Text("통합 검색 실행",
//                             style: TextStyle(fontSize: 18)),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//             if (_searchResults.isNotEmpty)
//               Padding(
//                 padding:
//                     const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
//                 child: Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     Text("검색 결과: ${_searchResults.length}건",
//                         style: const TextStyle(
//                             fontWeight: FontWeight.bold,
//                             fontSize: 16,
//                             color: Colors.indigo)),
//                     const Text("💡 내용을 꾹 누르면 복사 가능",
//                         style: TextStyle(fontSize: 12, color: Colors.grey)),
//                   ],
//                 ),
//               ),
//             SelectionArea(
//               child: ListView.builder(
//                 shrinkWrap: true,
//                 physics: const NeverScrollableScrollPhysics(),
//                 itemCount: _searchResults.length,
//                 itemBuilder: (context, index) {
//                   final item = _searchResults[index];
//                   return Card(
//                     margin:
//                         const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//                     elevation: 3,
//                     shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(12)),
//                     child: Padding(
//                       padding: const EdgeInsets.all(12.0),
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Row(
//                             children: [
//                               const CircleAvatar(
//                                 backgroundColor: Colors.indigo,
//                                 child: Icon(Icons.directions_car,
//                                     color: Colors.white),
//                               ),
//                               const SizedBox(width: 12),
//                               Expanded(
//                                 child: SelectableText(
//                                   "${item['car'] ?? '번호없음'} (${item['model'] ?? '차종없음'})",
//                                   style: const TextStyle(
//                                       fontSize: 18,
//                                       fontWeight: FontWeight.bold,
//                                       color: Colors.indigo),
//                                 ),
//                               ),
//                             ],
//                           ),
//                           const Divider(height: 20),
//                           _buildResultRow(Icons.person, "성명", item['name']),
//                           _buildResultRow(Icons.phone, "연락처", item['phone']),
//                           _buildResultRow(Icons.home, "동호수", item['room']),
//                         ],
//                       ),
//                     ),
//                   );
//                 },
//               ),
//             ),
//             if (_isLoading)
//               const Padding(
//                   padding: EdgeInsets.all(20),
//                   child: CircularProgressIndicator()),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildResultRow(IconData icon, String label, dynamic value) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 4),
//       child: Row(
//         children: [
//           Icon(icon, size: 18, color: Colors.indigo.withOpacity(0.7)),
//           const SizedBox(width: 8),
//           Text("$label: ",
//               style: const TextStyle(
//                   fontWeight: FontWeight.bold, color: Colors.grey)),
//           Expanded(
//             child: SelectableText(
//               "${value ?? '정보없음'}",
//               style: const TextStyle(fontSize: 15),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import 'dart:convert';

// void main() => runApp(const MyApp());

// class MyApp extends StatelessWidget {
//   const MyApp({super.key});
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       debugShowCheckedModeBanner: false,
//       theme: ThemeData(primarySwatch: Colors.indigo, useMaterial3: true),
//       home: const VehicleSearchScreen(),
//     );
//   }
// }

// class VehicleSearchScreen extends StatefulWidget {
//   const VehicleSearchScreen({super.key});
//   @override
//   State<VehicleSearchScreen> createState() => _VehicleSearchScreenState();
// }

// class _VehicleSearchScreenState extends State<VehicleSearchScreen> {
//   // 컨트롤러 선언
//   final _nameController = TextEditingController();
//   final _carController = TextEditingController();
//   final _phoneController = TextEditingController();
//   final _roomController = TextEditingController();

//   List<dynamic> _searchResults = [];
//   bool _isLoading = false;

//   Future<void> _search() async {
//     setState(() => _isLoading = true);
//     FocusScope.of(context).unfocus(); // 키보드 닫기

//     try {
//       print(
//           "📡 요청 시작: https://n8n-production-01e0.up.railway.app/webhook/search-vehicle");
//       final url = Uri.parse(
//           'https://n8n-production-01e0.up.railway.app/webhook-test/search-vehicle');

//       final response = await http
//           .post(
//             url,
//             headers: {"Content-Type": "application/json"},
//             body: jsonEncode({
//               "name": _nameController.text.trim(),
//               "car": _carController.text.trim(),
//               "phone": _phoneController.text.trim(),
//               "room": _roomController.text.trim(),
//             }),
//           )
//           .timeout(const Duration(seconds: 10));

//       print("✅ 응답 코드: ${response.statusCode}");
//       print("📦 응답 내용: ${response.body}");

//       if (response.statusCode == 200) {
//         if (response.body.isNotEmpty) {
//           final decodedData = jsonDecode(response.body);
//           print("🧠 디코딩된 데이터 타입: ${decodedData.runtimeType}");

//           setState(() {
//             if (decodedData is List) {
//               _searchResults = decodedData;
//             } else if (decodedData is Map) {
//               _searchResults = [decodedData]; // 단일 객체면 리스트로 감싸기
//             } else {
//               _searchResults = [];
//             }
//           });

//           if (_searchResults.isEmpty) {
//             ScaffoldMessenger.of(context)
//                 .showSnackBar(const SnackBar(content: Text("검색 결과가 비어 있습니다.")));
//           }
//         } else {
//           ScaffoldMessenger.of(context)
//               .showSnackBar(const SnackBar(content: Text("서버에서 빈 응답을 보냈습니다.")));
//         }
//       } else {
//         ScaffoldMessenger.of(context).showSnackBar(SnackBar(
//             content: Text("서버 에러 (${response.statusCode}): ${response.body}")));
//       }
//     } catch (e) {
//       print("❌ 에러 발생: $e");
//       ScaffoldMessenger.of(context)
//           .showSnackBar(SnackBar(content: Text("연결 에러: $e")));
//     } finally {
//       setState(() => _isLoading = false);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("차량 통합 검색 (v2.0)",
//             style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
//         backgroundColor: Colors.indigo,
//         centerTitle: true,
//       ),
//       body: SingleChildScrollView(
//         child: Column(
//           children: [
//             Padding(
//               padding: const EdgeInsets.all(16.0),
//               child: Card(
//                 elevation: 4,
//                 child: Padding(
//                   padding: const EdgeInsets.all(12.0),
//                   child: Column(
//                     children: [
//                       TextField(
//                           controller: _nameController,
//                           decoration: const InputDecoration(
//                               labelText: "성명", prefixIcon: Icon(Icons.person))),
//                       TextField(
//                           controller: _carController,
//                           decoration: const InputDecoration(
//                               labelText: "차량번호 (뒷4자리)",
//                               prefixIcon: Icon(Icons.directions_car))),
//                       TextField(
//                           controller: _phoneController,
//                           decoration: const InputDecoration(
//                               labelText: "전화번호 (뒷자리)",
//                               prefixIcon: Icon(Icons.phone))),
//                       TextField(
//                           controller: _roomController,
//                           decoration: const InputDecoration(
//                               labelText: "동-호수 (예: 107-2001)",
//                               prefixIcon: Icon(Icons.home))),
//                       const SizedBox(height: 15),
//                       ElevatedButton(
//                         onPressed: _search,
//                         style: ElevatedButton.styleFrom(
//                             minimumSize: const Size(double.infinity, 50),
//                             backgroundColor: Colors.indigo,
//                             foregroundColor: Colors.white),
//                         child: const Text("통합 검색 실행",
//                             style: TextStyle(fontSize: 18)),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//             if (_searchResults.isNotEmpty)
//               Padding(
//                 padding:
//                     const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
//                 child: Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     Text("검색 결과: ${_searchResults.length}건",
//                         style: const TextStyle(
//                             fontWeight: FontWeight.bold,
//                             fontSize: 16,
//                             color: Colors.indigo)),
//                     const Text("💡 내용을 꾹 누르면 복사 가능",
//                         style: TextStyle(fontSize: 12, color: Colors.grey)),
//                   ],
//                 ),
//               ),
//             SelectionArea(
//               child: ListView.builder(
//                 shrinkWrap: true,
//                 physics: const NeverScrollableScrollPhysics(),
//                 itemCount: _searchResults.length,
//                 itemBuilder: (context, index) {
//                   final item = _searchResults[index];
//                   return Card(
//                     margin:
//                         const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//                     elevation: 3,
//                     shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(12)),
//                     child: Padding(
//                       padding: const EdgeInsets.all(12.0),
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Row(
//                             children: [
//                               const CircleAvatar(
//                                 backgroundColor: Colors.indigo,
//                                 child: Icon(Icons.directions_car,
//                                     color: Colors.white),
//                               ),
//                               const SizedBox(width: 12),
//                               Expanded(
//                                 child: SelectableText(
//                                   "${item['car'] ?? '번호없음'} (${item['model'] ?? '차종없음'})",
//                                   style: const TextStyle(
//                                       fontSize: 18,
//                                       fontWeight: FontWeight.bold,
//                                       color: Colors.indigo),
//                                 ),
//                               ),
//                             ],
//                           ),
//                           const Divider(height: 20),
//                           _buildResultRow(Icons.person, "성명", item['name']),
//                           _buildResultRow(Icons.phone, "연락처", item['phone']),
//                           _buildResultRow(Icons.home, "동호수", item['room']),
//                         ],
//                       ),
//                     ),
//                   );
//                 },
//               ),
//             ),
//             if (_isLoading)
//               const Padding(
//                   padding: EdgeInsets.all(20),
//                   child: CircularProgressIndicator()),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildResultRow(IconData icon, String label, dynamic value) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 4),
//       child: Row(
//         children: [
//           Icon(icon, size: 18, color: Colors.indigo.withOpacity(0.7)),
//           const SizedBox(width: 8),
//           Text("$label: ",
//               style: const TextStyle(
//                   fontWeight: FontWeight.bold, color: Colors.grey)),
//           Expanded(
//             child: SelectableText(
//               "${value ?? '정보없음'}",
//               style: const TextStyle(fontSize: 15),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
