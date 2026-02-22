import 'package:flutter/material.dart';

class DataCorrectionRequestPage extends StatefulWidget {
  const DataCorrectionRequestPage({super.key});

  @override
  State<DataCorrectionRequestPage> createState() => _DataCorrectionRequestPageState();
}

class _DataCorrectionRequestPageState extends State<DataCorrectionRequestPage> {
  final _formKey = GlobalKey<FormState>();

  String _requestType = 'Edit';
  final TextEditingController _registrationController = TextEditingController();
  final TextEditingController _reasonController = TextEditingController();
  final TextEditingController _requesterMobileController = TextEditingController();

  @override
  void dispose() {
    _registrationController.dispose();
    _reasonController.dispose();
    _requesterMobileController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Data Correction Request')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              DropdownButtonFormField<String>(
                value: _requestType,
                decoration: const InputDecoration(
                  labelText: 'Request Type',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: 'Edit', child: Text('Edit')),
                  DropdownMenuItem(value: 'Remove', child: Text('Remove')),
                ],
                onChanged: (value) {
                  setState(() {
                    _requestType = value ?? 'Edit';
                  });
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _registrationController,
                decoration: const InputDecoration(
                  labelText: 'Registration Number',
                  hintText: 'e.g., ICA/0106',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _reasonController,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Reason',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _requesterMobileController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: "Requester's Mobile Number",
                  border: OutlineInputBorder(),
                ),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () {
                  if (!_formKey.currentState!.validate()) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Request submitted (dummy).')),
                  );
                },
                child: const Text('Submit Request'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
