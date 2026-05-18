import 'package:flutter/material.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';

class QuestionTableWidget extends StatelessWidget {
  final List<List<List<String>>> tables;
  final String? title;

  const QuestionTableWidget({super.key, required this.tables, this.title});

  @override
  Widget build(BuildContext context) {
    if (tables.isEmpty) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.orange[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.orange[300]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.table_chart, color: Colors.orange[600], size: 20),
                  const SizedBox(width: 8),
                  Text(
                    title ?? 'Table:',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.swipe, color: Colors.orange[700], size: 16),
                  const SizedBox(width: 6),
                  Text(
                    'Swipe to scroll',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.orange[700],
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          const SizedBox(height: 12),
          // Render all tables
          ...tables.map((table) => _buildTable(table)),
        ],
      ),
    );
  }

  Widget _buildTable(List<List<String>> tableData) {
    if (tableData.isEmpty) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border, width: 2),
        boxShadow: [
          BoxShadow(
            color: AppColors.border.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxHeight: 400, // Giới hạn chiều cao để không dài quá
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.vertical,
            child: DataTable(
              headingRowHeight: 50,
              dataRowMinHeight: 40,
              dataRowMaxHeight: 60,
              border: TableBorder.all(color: AppColors.black, width: 1),
              headingRowColor: WidgetStateProperty.all(AppColors.border),
              columnSpacing: 16,
              horizontalMargin: 12,
              columns: _buildColumns(tableData.first),
              rows: _buildRows(tableData.skip(1).toList()),
            ),
          ),
        ),
      ),
    );
  }

  List<DataColumn> _buildColumns(List<String> headers) {
    return headers.map((header) {
      return DataColumn(
        label: Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              header,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: AppColors.black,
              ),
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              maxLines: 2,
            ),
          ),
        ),
      );
    }).toList();
  }

  List<DataRow> _buildRows(List<List<String>> rows) {
    return rows.map((row) {
      return DataRow(
        cells:
            row.map((cell) {
              return DataCell(
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    cell,
                    style: const TextStyle(fontSize: 13),
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                    maxLines: 3,
                  ),
                ),
              );
            }).toList(),
      );
    }).toList();
  }
}
