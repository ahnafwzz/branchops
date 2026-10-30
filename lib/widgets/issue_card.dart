import 'package:flutter/material.dart';

import '../models/issue.dart';
import '../screens/issue_detail_screen.dart';
import '../utils/konstanta.dart';

class IssueCard extends StatelessWidget {
  final Issue issue;

  const IssueCard({super.key, required this.issue});

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => IssueDetailScreen(issueId: issue.id),
            ),
          );
        },
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            border: Border(
              left: BorderSide(width: 8, color: warnaPrioritas(issue.prioritas)),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                issue.judul,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 4),
              Text('${issue.kategori}  -  ${issue.prioritas}'),
              const SizedBox(height: 4),
              Text('Status: ${issue.status}'),
            ],
          ),
        ),
      ),
    );
  }
}
