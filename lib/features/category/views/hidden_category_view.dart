import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../controllers/category_controller.dart';
import 'category_view.dart';

/// 삭제(숨김)한 카테고리 목록. '되살리기'를 누르면 다시 카테고리 관리·내역 선택 목록에 나온다.
class HiddenCategoryView extends ConsumerWidget {
  const HiddenCategoryView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hidden = ref.watch(hiddenCategoriesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('숨긴 카테고리'),
        centerTitle: true,
      ),
      body: hidden.isEmpty
          ? const Center(
              child: Text(
                '숨긴 카테고리가 없습니다.',
                style: TextStyle(color: Colors.grey, fontSize: 16),
              ),
            )
          : ListView.builder(
              itemCount: hidden.length,
              itemBuilder: (context, index) {
                final category = hidden[index];
                return ListTile(
                  title: Text(category.name),
                  subtitle: Text(CategoryView.typeLabel(category.type)),
                  trailing: IconButton(
                    icon: const Icon(Icons.restore),
                    tooltip: '되살리기',
                    onPressed: () {
                      ref.read(categoryProvider.notifier).restoreCategory(category.id);
                    },
                  ),
                );
              },
            ),
    );
  }
}
