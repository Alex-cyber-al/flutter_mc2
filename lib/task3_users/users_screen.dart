import 'package:flutter/material.dart';
import 'user_model.dart';
import 'users_repository.dart';

class UsersScreen extends StatefulWidget {
  final UsersRepository repository;

  const UsersScreen({super.key, required this.repository});

  @override
  State<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends State<UsersScreen> {
  bool _isLoading = true;
  String? _error;
  List<User> _users = [];
  bool _isFromCache = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final result = await widget.repository.fetchUsers();
      setState(() {
        _users = result.users;
        _isFromCache = result.isFromCache;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Завдання 3: Користувачі'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadData),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_error!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.red)),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _loadData,
                child: const Text('Повторити'),
              ),
            ],
          ),
        ),
      );
    }

    if (_users.isEmpty) {
      return const Center(child: Text('Список користувачів порожній'));
    }

    return Column(
      children: [
        if (_isFromCache)
          Container(
            width: double.infinity,
            color: Colors.amber.shade200,
            padding: const EdgeInsets.all(8),
            child: const Text(
              'Офлайн-режим: показано кешовані дані',
              textAlign: TextAlign.center,
            ),
          ),
        Expanded(
          child: ListView.builder(
            itemCount: _users.length,
            itemBuilder: (context, index) {
              final user = _users[index];
              return ListTile(
                leading: CircleAvatar(child: Text('${user.id}')),
                title: Text(user.name),
                subtitle: Text('${user.email}\nМісто: ${user.address.city}, ${user.address.street}'),
                isThreeLine: true,
              );
            },
          ),
        ),
      ],
    );
  }
}
