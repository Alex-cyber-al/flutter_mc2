import 'package:flutter/material.dart';
import 'search_history_service.dart';

class SearchScreen extends StatefulWidget {
  final SearchHistoryService service;

  const SearchScreen({super.key, required this.service});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  late List<String> _history;

  @override
  void initState() {
    super.initState();
    _history = widget.service.getAll();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submitSearch(String value) async {
    await widget.service.add(value);
    _controller.clear();
    setState(() {
      _history = widget.service.getAll();
    });
  }

  Future<void> _removeItem(String item) async {
    await widget.service.remove(item);
    setState(() {
      _history = widget.service.getAll();
    });
  }

  Future<void> _clearAll() async {
    await widget.service.clear();
    setState(() {
      _history = [];
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Завдання 1: Історія пошуку'),
        actions: [
          if (_history.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep),
              tooltip: 'Очистити все',
              onPressed: _clearAll,
            ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    key: const Key('search_input'),
                    controller: _controller,
                    decoration: const InputDecoration(
                      labelText: 'Пошуковий запит',
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: _submitSearch,
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  key: const Key('search_button'),
                  onPressed: () => _submitSearch(_controller.text),
                  child: const Text('Пошук'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Expanded(
              child: _history.isEmpty
                  ? const Center(child: Text('Історія пошуку порожня'))
                  : ListView.builder(
                      itemCount: _history.length,
                      itemBuilder: (context, index) {
                        final item = _history[index];
                        return ListTile(
                          leading: const Icon(Icons.history),
                          title: Text(item),
                          trailing: IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: () => _removeItem(item),
                          ),
                          onTap: () => _submitSearch(item),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
