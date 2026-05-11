import 'package:flutter/material.dart';

import '../../core/ui/app_toast.dart';
import '../../shared/forms/forms.dart';

enum _Gender { male, female, other }

extension on _Gender {
  String get label => switch (this) {
        _Gender.male => 'Male',
        _Gender.female => 'Female',
        _Gender.other => 'Other',
      };
}

class FormShowcasePage extends StatefulWidget {
  const FormShowcasePage({super.key});

  @override
  State<FormShowcasePage> createState() => _FormShowcasePageState();
}

class _FormShowcasePageState extends State<FormShowcasePage> {
  String? _name;
  String? _bio;
  String? _password;
  String? _search;
  String? _email;
  String? _phone;
  num? _amount;
  String? _code;
  _Gender? _gender;
  List<String> _tags = [];
  String? _radio;
  List<String> _checkbox = [];
  bool _switchVal = false;
  String? _segment;
  String? _chip;
  DateTime? _birthday;
  TimeOfDay? _time;
  DateTime? _dateTime;
  AppDateRange? _dateRange;
  double _slider = 30;
  int _rating = 3;
  Color? _color;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Form Showcase')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AppFormSection(
            title: 'Text fields',
            children: [
              AppTextField(
                label: 'Name',
                hint: 'Your nickname',
                value: _name,
                required: true,
                onChanged: (v) => setState(() => _name = v),
              ),
              AppTextArea(
                label: 'Bio',
                value: _bio,
                maxLength: 100,
                onChanged: (v) => setState(() => _bio = v),
              ),
              AppPasswordField(
                label: 'Password',
                value: _password,
                onChanged: (v) => setState(() => _password = v),
              ),
              AppSearchField(
                hint: 'Search…',
                value: _search,
                onChanged: (v) => setState(() => _search = v),
              ),
              AppEmailField(
                label: 'Email',
                value: _email,
                onChanged: (v) => setState(() => _email = v),
              ),
              AppPhoneField(
                label: 'Phone',
                value: _phone,
                onChanged: (v) => setState(() => _phone = v),
              ),
              AppNumberField(
                label: 'Amount',
                allowDecimal: true,
                value: _amount,
                onChanged: (v) => setState(() => _amount = v),
              ),
              AppCodeField(
                label: 'SMS code',
                length: 6,
                value: _code,
                onChanged: (v) => setState(() => _code = v),
              ),
            ],
          ),
          const SizedBox(height: 24),
          AppFormSection(
            title: 'Selectors',
            children: [
              AppDropdown<_Gender>(
                label: 'Gender',
                value: _gender,
                items: _Gender.values,
                itemLabel: (g) => g.label,
                onChanged: (v) => setState(() => _gender = v),
              ),
              AppMultiSelect<String>(
                label: 'Tags',
                value: _tags,
                items: const ['Flutter', 'Dart', 'Riverpod', 'go_router'],
                itemLabel: (t) => t,
                onChanged: (v) => setState(() => _tags = v),
              ),
              AppRadioGroup<String>(
                label: 'Plan',
                value: _radio,
                items: const ['Free', 'Pro', 'Team'],
                itemLabel: (s) => s,
                onChanged: (v) => setState(() => _radio = v),
              ),
              AppCheckboxGroup<String>(
                label: 'Hobbies',
                value: _checkbox,
                items: const ['Code', 'Music', 'Sports'],
                itemLabel: (s) => s,
                onChanged: (v) => setState(() => _checkbox = v),
              ),
              AppSwitch(
                label: 'Notifications',
                helperText: 'Push updates to this device',
                value: _switchVal,
                onChanged: (v) => setState(() => _switchVal = v),
              ),
              AppSegmentedControl<String>(
                label: 'View',
                value: _segment,
                items: const ['Day', 'Week', 'Month'],
                itemLabel: (s) => s,
                onChanged: (v) => setState(() => _segment = v),
              ),
              AppChipSelect<String>(
                label: 'Topic',
                value: _chip,
                items: const ['UI', 'API', 'State', 'Test'],
                itemLabel: (s) => s,
                onSingleChanged: (v) => setState(() => _chip = v),
              ),
            ],
          ),
          const SizedBox(height: 24),
          AppFormSection(
            title: 'Date / time',
            children: [
              AppDatePicker(
                label: 'Birthday',
                value: _birthday,
                onChanged: (v) => setState(() => _birthday = v),
              ),
              AppTimePicker(
                label: 'Time',
                value: _time,
                onChanged: (v) => setState(() => _time = v),
              ),
              AppDateTimePicker(
                label: 'Date + time',
                value: _dateTime,
                onChanged: (v) => setState(() => _dateTime = v),
              ),
              AppDateRangePicker(
                label: 'Date range',
                value: _dateRange,
                onChanged: (v) => setState(() => _dateRange = v),
              ),
            ],
          ),
          const SizedBox(height: 24),
          AppFormSection(
            title: 'Advanced',
            children: [
              AppSlider(
                label: 'Volume',
                value: _slider,
                onChanged: (v) => setState(() => _slider = v),
              ),
              AppRating(
                label: 'Rating',
                value: _rating,
                onChanged: (v) => setState(() => _rating = v),
              ),
              AppFileUploadField(
                label: 'Attachments',
                value: const [],
                onPick: () => AppToast.info('Phase 6 wires file_picker'),
              ),
              AppImageUploadField(
                label: 'Photos',
                value: const [],
                onPick: () => AppToast.info('Phase 6 wires image_picker'),
              ),
              AppColorPicker(
                label: 'Theme color',
                value: _color,
                onChanged: (v) => setState(() => _color = v),
              ),
              AppLocationField(
                label: 'Location',
                hint: '(picker not wired)',
                value: null,
              ),
            ],
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: () => AppToast.success('Submitted'),
            child: const Text('Submit'),
          ),
        ],
      ),
    );
  }
}
