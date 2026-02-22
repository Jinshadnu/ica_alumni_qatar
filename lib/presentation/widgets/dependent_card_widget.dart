import 'package:flutter/material.dart';

class DependentCardWidget extends StatelessWidget {
  const DependentCardWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFEEEEEE), // Light gray background
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
            // Header
            const Text(
              'Dependent Card',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                fontStyle: FontStyle.italic,
                color: Color(0xFF333333),
              ),
            ),
            const SizedBox(height: 16),
            
            // List of Dependents
            _buildDependentItem('1)', 'Nisi M.K', 'Wife', '12345678911', '25-04-1988'),
            const SizedBox(height: 12),
            _buildDependentItem('2)', 'Nazli Abdul Lathief', 'Kid', '12345678911', '01-10-2009'),
            const SizedBox(height: 12),
            _buildDependentItem('3)', 'Namyla Abdul Lathief', 'Kid', '12345678911', '30-09-2013'),
            const SizedBox(height: 12),
            _buildDependentItem('4)', 'Nahwa Abdul Lathief', 'Kid', '12345678911', '05-05-2021'),
        ],
      ),
    );
  }

  Widget _buildDependentItem(String index, String name, String relationship, String id, String dob) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(index, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: Colors.black87)),
        const SizedBox(width: 8),
        Expanded(
          flex: 6,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Name:- $name', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.normal, color: Colors.black87)),
              const SizedBox(height: 2),
              Text('Relationships :- $relationship', style: const TextStyle(fontSize: 10, color: Colors.black54)),
            ],
          ),
        ),
        const SizedBox(width: 4),
        Expanded(
          flex: 5,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
               Text('ID # :- $id', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.normal, color: Colors.black87)),
               const SizedBox(height: 2),
               Text('DOB:- $dob', style: const TextStyle(fontSize: 10, color: Colors.black54)),
            ],
          ),
        ),
      ],
    );
  }
}
