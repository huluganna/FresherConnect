import 'package:material_ui/material_ui.dart';
import '../../services/experience_service.dart';

class AddExperienceScreen extends StatefulWidget {
  const AddExperienceScreen({super.key});

  @override
  State<AddExperienceScreen> createState() => _AddExperienceScreenState();
}

class _AddExperienceScreenState extends State<AddExperienceScreen> {
  final _formKey = GlobalKey<FormState>();

  final _companyController = TextEditingController();
  final _roleController = TextEditingController();
  final _dateController = TextEditingController(
    text: DateTime.now().toIso8601String().substring(0, 10),
  );
  final _roundsController = TextEditingController(text: '3');
  final _questionsController = TextEditingController();
  final _experienceController = TextEditingController();
  final _tipsController = TextEditingController();

  String _selectedDifficulty = 'Medium';
  bool _isSubmitting = false;

  @override
  void dispose() {
    _companyController.dispose();
    _roleController.dispose();
    _dateController.dispose();
    _roundsController.dispose();
    _questionsController.dispose();
    _experienceController.dispose();
    _tipsController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(2020),
      lastDate: now,
    );
    if (picked != null) {
      setState(() {
        _dateController.text = picked.toIso8601String().substring(0, 10);
      });
    }
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    final result = await ExperienceService.submitExperience(
      companyName: _companyController.text.trim(),
      jobRole: _roleController.text.trim(),
      interviewDate: _dateController.text.trim(),
      roundsCount: int.parse(_roundsController.text.trim()),
      questions: _questionsController.text.trim(),
      difficulty: _selectedDifficulty,
      experience: _experienceController.text.trim(),
      preparationTips: _tipsController.text.trim(),
    );

    setState(() => _isSubmitting = false);

    if (result['success'] == true) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'Experience shared successfully!'),
          backgroundColor: Colors.green.shade700,
        ),
      );
      Navigator.pop(context, true); // return true to trigger list refresh
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'Failed to submit experience.'),
          backgroundColor: Colors.red.shade700,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Share Interview Experience'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Help fellow students learn from your interview journey.',
                style: TextStyle(color: Colors.grey, fontSize: 13),
              ),
              const SizedBox(height: 16),

              // Company Name
              TextFormField(
                controller: _companyController,
                decoration: const InputDecoration(
                  labelText: 'Company Name *',
                  hintText: 'e.g. Google, Infosys, TCS',
                  prefixIcon: Icon(Icons.business),
                  border: OutlineInputBorder(),
                ),
                validator: (val) => val == null || val.trim().isEmpty ? 'Please enter company name' : null,
              ),
              const SizedBox(height: 14),

              // Job Role
              TextFormField(
                controller: _roleController,
                decoration: const InputDecoration(
                  labelText: 'Job Role *',
                  hintText: 'e.g. Graduate Software Engineer',
                  prefixIcon: Icon(Icons.badge_outlined),
                  border: OutlineInputBorder(),
                ),
                validator: (val) => val == null || val.trim().isEmpty ? 'Please enter job role' : null,
              ),
              const SizedBox(height: 14),

              // Date & Rounds Row
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: TextFormField(
                      controller: _dateController,
                      readOnly: true,
                      onTap: _selectDate,
                      decoration: const InputDecoration(
                        labelText: 'Interview Date *',
                        prefixIcon: Icon(Icons.calendar_month_outlined),
                        border: OutlineInputBorder(),
                      ),
                      validator: (val) => val == null || val.isEmpty ? 'Required' : null,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: TextFormField(
                      controller: _roundsController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Rounds *',
                        prefixIcon: Icon(Icons.repeat),
                        border: OutlineInputBorder(),
                      ),
                      validator: (val) {
                        if (val == null || val.isEmpty) return 'Required';
                        final num = int.tryParse(val);
                        if (num == null || num <= 0) return 'Invalid';
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Difficulty Dropdown
              DropdownButtonFormField<String>(
                initialValue: _selectedDifficulty,
                decoration: const InputDecoration(
                  labelText: 'Difficulty Level *',
                  prefixIcon: Icon(Icons.bar_chart_rounded),
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: 'Easy', child: Text('Easy')),
                  DropdownMenuItem(value: 'Medium', child: Text('Medium')),
                  DropdownMenuItem(value: 'Hard', child: Text('Hard')),
                ],
                onChanged: (val) {
                  if (val != null) setState(() => _selectedDifficulty = val);
                },
              ),
              const SizedBox(height: 14),

              // Questions Asked
              TextFormField(
                controller: _questionsController,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Questions Asked *',
                  hintText: 'List the technical, coding, or HR questions asked during the rounds...',
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(),
                ),
                validator: (val) => val == null || val.trim().isEmpty ? 'Please list questions asked' : null,
              ),
              const SizedBox(height: 14),

              // Overall Experience
              TextFormField(
                controller: _experienceController,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Overall Experience *',
                  hintText: 'Describe how the interview went, rounds format, timeline, etc...',
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(),
                ),
                validator: (val) => val == null || val.trim().isEmpty ? 'Please describe your overall experience' : null,
              ),
              const SizedBox(height: 14),

              // Preparation Tips
              TextFormField(
                controller: _tipsController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Preparation Tips *',
                  hintText: 'Key topics to study, resources used, or advice for juniors...',
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(),
                ),
                validator: (val) => val == null || val.trim().isEmpty ? 'Please share preparation tips' : null,
              ),
              const SizedBox(height: 24),

              // Submit Button
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: _isSubmitting ? null : _submitForm,
                  icon: _isSubmitting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Icon(Icons.send_rounded),
                  label: Text(
                    _isSubmitting ? 'Submitting...' : 'Publish Experience',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}
