import 'package:flutter/material.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import '../models/event_model.dart';
import '../services/api_service.dart';

class EventListPage extends StatefulWidget {
  const EventListPage({super.key});

  @override
  State<EventListPage> createState() => _EventListPageState();
}

class _EventListPageState extends State<EventListPage> {
  static const _pageSize = 5;
  final PagingController<int, EventModel> _pagingController = PagingController(firstPageKey: 1);
  final ApiService _apiService = ApiService(); // Khởi tạo service

  @override
  void initState() {
    _pagingController.addPageRequestListener((pageKey) => _fetchPage(pageKey));
    super.initState();
  }

  Future<void> _fetchPage(int pageKey) async {
    try {
      final newItems = await _apiService.fetchEvents(pageKey, _pageSize);
      final isLastPage = newItems.length < _pageSize;
      if (isLastPage) {
        _pagingController.appendLastPage(newItems);
      } else {
        _pagingController.appendPage(newItems, pageKey + 1);
      }
    } catch (error) {
      _pagingController.error = error;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tech-Events Hub')),
      body: PagedListView<int, EventModel>(
        pagingController: _pagingController,
        builderDelegate: PagedChildBuilderDelegate<EventModel>(
          itemBuilder: (context, item, index) => Card(
            margin: const EdgeInsets.all(10),
            child: ListTile(
              title: Text(item.title, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(item.description, maxLines: 2),
              trailing: ElevatedButton(
                onPressed: () => _showRegisterForm(context, item.id),
                child: const Text("Đăng ký"),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showRegisterForm(BuildContext context, int eventId) {
    final formKey = GlobalKey<FormState>();
    String name = '', email = '', phone = '';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom, left: 20, right: 20, top: 20),
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("Đăng ký tham gia", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              TextFormField(
                decoration: const InputDecoration(labelText: "Họ tên"),
                validator: (v) => v!.isEmpty ? "Nhập tên" : null,
                onSaved: (v) => name = v!,
              ),
              TextFormField(
                decoration: const InputDecoration(labelText: "Email"),
                validator: (v) => !v!.contains('@') ? "Email sai" : null,
                onSaved: (v) => email = v!,
              ),
              TextFormField(
                decoration: const InputDecoration(labelText: "Số điện thoại"),
                validator: (v) => v!.length < 10 ? "SĐT sai" : null,
                onSaved: (v) => phone = v!,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () async {
                  if (formKey.currentState!.validate()) {
                    formKey.currentState!.save();
                    bool success = await _apiService.registerEvent(
                        name: name, email: email, phone: phone, eventId: eventId
                    );
                    if (success) {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Thành công!")));
                    }
                  }
                },
                child: const Text("Gửi"),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _pagingController.dispose();
    super.dispose();
  }
}