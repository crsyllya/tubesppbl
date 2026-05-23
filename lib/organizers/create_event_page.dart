import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/event_model.dart';
import '../../models/ticket_model.dart';
import '../../providers/event_provider.dart';
import '../../providers/user_provider.dart';
import '../theme.dart';
import '../constans.dart';

class CreateEventPage extends StatefulWidget {
  const CreateEventPage({super.key});
  @override
  State<CreateEventPage> createState() => _CreateEventPageState();
}

class _CreateEventPageState extends State<CreateEventPage> {
  int _step = 0;

  // Step 1 - Basic Info
  final _titleCtrl    = TextEditingController();
  final _descCtrl     = TextEditingController();
  final _orgNameCtrl  = TextEditingController();
  String _genre       = 'Jazz';
  String _category    = 'Concert';

  // Step 2 - Schedule
  final _startDateCtrl  = TextEditingController();
  final _endDateCtrl    = TextEditingController();
  final _startTimeCtrl  = TextEditingController();
  final _endTimeCtrl    = TextEditingController();
  final _venueCtrl      = TextEditingController();
  final _addressCtrl    = TextEditingController();
  final _capacityCtrl   = TextEditingController();
  String _venueType     = 'Physical';

  // Step 3 - Tickets
  final List<Map<String, TextEditingController>> _ticketTypes = [];

  final _formKey1 = GlobalKey<FormState>();
  final _formKey2 = GlobalKey<FormState>();

  @override
  void dispose() {
    _titleCtrl.dispose(); _descCtrl.dispose(); _orgNameCtrl.dispose();
    _startDateCtrl.dispose(); _endDateCtrl.dispose();
    _startTimeCtrl.dispose(); _endTimeCtrl.dispose();
    _venueCtrl.dispose(); _addressCtrl.dispose(); _capacityCtrl.dispose();
    for (var t in _ticketTypes) {
      t.values.forEach((c) => c.dispose());
    }
    super.dispose();
  }

  void _addTicketType() {
    setState(() {
      _ticketTypes.add({
        'name':  TextEditingController(),
        'price': TextEditingController(),
        'quota': TextEditingController(),
        'min':   TextEditingController(text: '1'),
        'max':   TextEditingController(text: '5'),
      });
    });
  }

  Future<void> _submit() async {
    final user = context.read<UserProvider>().currentUser!;
    final event = EventModel(
      title:         _titleCtrl.text.trim(),
      description:   _descCtrl.text.trim(),
      genre:         _genre,
      venue:         _venueCtrl.text.trim(),
      address:       _addressCtrl.text.trim(),
      date:          _startDateCtrl.text.trim(),
      startTime:     _startTimeCtrl.text.trim(),
      endTime:       _endTimeCtrl.text.trim(),
      capacity:      int.tryParse(_capacityCtrl.text) ?? 0,
      organizerId:   user.id!,
      organizerName: _orgNameCtrl.text.trim().isEmpty ? user.name : _orgNameCtrl.text.trim(),
      status:        'pending',
    );

    final prov   = context.read<EventProvider>();
    final eventId = await prov.createEvent(event);

    // Save ticket types
    for (final t in _ticketTypes) {
      final type = TicketTypeModel(
        eventId: eventId,
        name:    t['name']!.text,
        price:   double.tryParse(t['price']!.text.replaceAll('.', '')) ?? 0,
        quota:   int.tryParse(t['quota']!.text) ?? 0,
        minBuy:  int.tryParse(t['min']!.text) ?? 1,
        maxBuy:  int.tryParse(t['max']!.text) ?? 5,
      );
      await prov.addTicketType(type);
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
      content: Text('Event berhasil disubmit! Menunggu persetujuan Admin.'),
      backgroundColor: AppColors.successMain,
      behavior: SnackBarBehavior.floating,
    ));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfacePage,
      appBar: AppBar(
        title: const Text('Create Event'),
        leading: const BackButton(),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: _StepIndicator(currentStep: _step),
        ),
      ),
      body: [
        _Step1BasicInfo(
          formKey: _formKey1,
          titleCtrl: _titleCtrl, descCtrl: _descCtrl,
          orgNameCtrl: _orgNameCtrl,
          genre: _genre, category: _category,
          onGenreChange: (v) => setState(() => _genre = v),
          onCategoryChange: (v) => setState(() => _category = v),
        ),
        _Step2Schedule(
          formKey: _formKey2,
          startDateCtrl: _startDateCtrl, endDateCtrl: _endDateCtrl,
          startTimeCtrl: _startTimeCtrl, endTimeCtrl: _endTimeCtrl,
          venueCtrl: _venueCtrl, addressCtrl: _addressCtrl,
          capacityCtrl: _capacityCtrl,
          venueType: _venueType,
          onVenueTypeChange: (v) => setState(() => _venueType = v),
        ),
        _Step3Tickets(
          ticketTypes: _ticketTypes,
          onAdd: _addTicketType,
          onRemove: (i) => setState(() => _ticketTypes.removeAt(i)),
        ),
      ][_step],
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(children: [
            if (_step > 0)
              Expanded(
                child: OutlinedButton(
                  onPressed: () => setState(() => _step--),
                  child: const Text('Back'),
                ),
              ),
            if (_step > 0) const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: FilledButton(
                onPressed: () {
                  if (_step == 0) {
                    if (_formKey1.currentState!.validate()) setState(() => _step++);
                  } else if (_step == 1) {
                    if (_formKey2.currentState!.validate()) setState(() => _step++);
                  } else {
                    _submit();
                  }
                },
                child: Text(
                  _step < 2 ? 'Continue' : 'Preview & Submit',
                  style: AppTextStyles.buttonLarge,
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

// ─── Step indicator ────────────────────────────────────────────────────────
class _StepIndicator extends StatelessWidget {
  final int currentStep;
  const _StepIndicator({required this.currentStep});
  @override
  Widget build(BuildContext context) {
    final steps = ['Basic Info', 'Schedule', 'Ticket'];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        children: steps.asMap().entries.map((e) {
          final done = e.key < currentStep;
          final active = e.key == currentStep;
          return Expanded(
            child: Row(children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 28, height: 28,
                decoration: BoxDecoration(
                  color: done || active ? AppColors.primaryMain : AppColors.surfacePage,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: done || active ? AppColors.primaryMain : AppColors.borderDefault,
                    width: 1.5,
                  ),
                ),
                child: Center(
                  child: done
                      ? const Icon(Icons.check, color: Colors.white, size: 14)
                      : Text('${e.key + 1}',
                          style: AppTextStyles.labelSmall.copyWith(
                            color: active ? Colors.white : AppColors.textMuted,
                          )),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(e.value,
                    style: AppTextStyles.labelSmall.copyWith(
                      color: active ? AppColors.primaryMain : AppColors.textMuted,
                      fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                    )),
              ),
              if (e.key < steps.length - 1)
                Expanded(child: Container(height: 1, color: AppColors.borderDefault)),
            ]),
          );
        }).toList(),
      ),
    );
  }
}

// ─── Step 1 ───────────────────────────────────────────────────────────────
class _Step1BasicInfo extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController titleCtrl, descCtrl, orgNameCtrl;
  final String genre, category;
  final ValueChanged<String> onGenreChange, onCategoryChange;

  const _Step1BasicInfo({
    required this.formKey,
    required this.titleCtrl, required this.descCtrl, required this.orgNameCtrl,
    required this.genre, required this.category,
    required this.onGenreChange, required this.onCategoryChange,
  });

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Event Title', style: AppTextStyles.labelLarge),
          const SizedBox(height: 6),
          TextFormField(
            controller: titleCtrl,
            decoration: const InputDecoration(hintText: 'Bandung Jazz Festival 2026'),
            validator: (v) => (v == null || v.isEmpty) ? 'Wajib diisi' : null,
          ),
          const SizedBox(height: 16),
          Text('Category', style: AppTextStyles.labelLarge),
          const SizedBox(height: 6),
          DropdownButtonFormField<String>(
            value: category,
            decoration: const InputDecoration(),
            items: ['Concert', 'Festival', 'DJ Event', 'Showcase']
                .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                .toList(),
            onChanged: (v) => onCategoryChange(v!),
          ),
          const SizedBox(height: 16),
          Text('Genre', style: AppTextStyles.labelLarge),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: AppConstants.genres.map((g) {
              final selected = genre == g;
              return ChoiceChip(
                label: Text(g),
                selected: selected,
                onSelected: (_) => onGenreChange(g),
                selectedColor: AppColors.primaryMain,
                labelStyle: AppTextStyles.labelSmall.copyWith(
                    color: selected ? Colors.white : AppColors.textBody),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          Text('Description', style: AppTextStyles.labelLarge),
          const SizedBox(height: 6),
          TextFormField(
            controller: descCtrl,
            maxLines: 4,
            decoration: const InputDecoration(hintText: 'Ceritakan tentang eventmu...'),
            validator: (v) => (v == null || v.isEmpty) ? 'Wajib diisi' : null,
          ),
          const SizedBox(height: 16),
          Text('Organizer Name', style: AppTextStyles.labelLarge),
          const SizedBox(height: 6),
          TextFormField(
            controller: orgNameCtrl,
            decoration: const InputDecoration(hintText: 'SoundWave Prod'),
          ),
          const SizedBox(height: 16),
          Text('Event Banner', style: AppTextStyles.labelLarge),
          const SizedBox(height: 6),
          GestureDetector(
            onTap: () {},
            child: Container(
              height: 120,
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.borderDefault, width: 1.5),
                borderRadius: AppRadius.mdBorderRadius,
                color: AppColors.surfacePage,
              ),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(Icons.cloud_upload_outlined, color: AppColors.textMuted, size: 32),
                const SizedBox(height: 6),
                Text('Tap to upload — JPG PNG', style: AppTextStyles.caption),
              ]),
            ),
          ),
        ]),
      ),
    );
  }
}

// ─── Step 2 ───────────────────────────────────────────────────────────────
class _Step2Schedule extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController startDateCtrl, endDateCtrl,
      startTimeCtrl, endTimeCtrl, venueCtrl, addressCtrl, capacityCtrl;
  final String venueType;
  final ValueChanged<String> onVenueTypeChange;

  const _Step2Schedule({
    required this.formKey,
    required this.startDateCtrl, required this.endDateCtrl,
    required this.startTimeCtrl, required this.endTimeCtrl,
    required this.venueCtrl, required this.addressCtrl, required this.capacityCtrl,
    required this.venueType, required this.onVenueTypeChange,
  });

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Date & Time', style: AppTextStyles.h4),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: _FieldLabel('Start Date', TextFormField(
              controller: startDateCtrl,
              decoration: const InputDecoration(hintText: '22 Juni 2026'),
              validator: (v) => (v == null || v.isEmpty) ? 'Wajib diisi' : null,
            ))),
            const SizedBox(width: 12),
            Expanded(child: _FieldLabel('End Date', TextFormField(
              controller: endDateCtrl,
              decoration: const InputDecoration(hintText: '22 Juni 2026'),
            ))),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: _FieldLabel('Start Time', TextFormField(
              controller: startTimeCtrl,
              decoration: const InputDecoration(hintText: '19:00'),
              validator: (v) => (v == null || v.isEmpty) ? 'Wajib diisi' : null,
            ))),
            const SizedBox(width: 12),
            Expanded(child: _FieldLabel('End Time', TextFormField(
              controller: endTimeCtrl,
              decoration: const InputDecoration(hintText: '23:00'),
            ))),
          ]),
          const SizedBox(height: 20),
          Text('Venue Type', style: AppTextStyles.h4),
          const SizedBox(height: 8),
          Row(children: ['Physical', 'Online', 'Hybrid'].map((t) {
            final sel = venueType == t;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(t),
                selected: sel,
                onSelected: (_) => onVenueTypeChange(t),
                selectedColor: AppColors.primaryMain,
                labelStyle: AppTextStyles.labelSmall
                    .copyWith(color: sel ? Colors.white : AppColors.textBody),
              ),
            );
          }).toList()),
          const SizedBox(height: 16),
          _FieldLabel('Venue Name', TextFormField(
            controller: venueCtrl,
            decoration: const InputDecoration(hintText: 'Telkom University'),
            validator: (v) => (v == null || v.isEmpty) ? 'Wajib diisi' : null,
          )),
          const SizedBox(height: 12),
          _FieldLabel('Full Address', TextFormField(
            controller: addressCtrl,
            decoration: const InputDecoration(hintText: 'Jl. Telekomunikasi, Bandung'),
            validator: (v) => (v == null || v.isEmpty) ? 'Wajib diisi' : null,
          )),
          const SizedBox(height: 12),
          _FieldLabel('Capacity', TextFormField(
            controller: capacityCtrl,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(hintText: '2000'),
            validator: (v) => (v == null || v.isEmpty) ? 'Wajib diisi' : null,
          )),
          const SizedBox(height: 12),
          Container(
            height: 100,
            decoration: BoxDecoration(
              color: AppColors.surfacePage,
              borderRadius: AppRadius.mdBorderRadius,
              border: Border.all(color: AppColors.borderDefault),
            ),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(Icons.location_on_outlined, color: AppColors.textMuted),
              const SizedBox(width: 8),
              Text('Pin location on map', style: AppTextStyles.body.copyWith(color: AppColors.textMuted)),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String label;
  final Widget child;
  const _FieldLabel(this.label, this.child);
  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: AppTextStyles.labelLarge),
      const SizedBox(height: 6),
      child,
    ]);
  }
}

// ─── Step 3 ───────────────────────────────────────────────────────────────
class _Step3Tickets extends StatelessWidget {
  final List<Map<String, TextEditingController>> ticketTypes;
  final VoidCallback onAdd;
  final ValueChanged<int> onRemove;

  const _Step3Tickets({
    required this.ticketTypes,
    required this.onAdd,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('Ticket types', style: AppTextStyles.h4),
          TextButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add, size: 18),
            label: const Text('+ Add'),
          ),
        ]),
        const SizedBox(height: 12),

        if (ticketTypes.isEmpty)
          GestureDetector(
            onTap: onAdd,
            child: Container(
              height: 80,
              decoration: BoxDecoration(
                border: Border.all(
                    color: AppColors.primaryMain, style: BorderStyle.solid),
                borderRadius: AppRadius.mdBorderRadius,
                color: AppColors.primaryTint,
              ),
              child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(Icons.add_circle_outline, color: AppColors.primaryMain),
                const SizedBox(width: 8),
                Text('Add a ticket type',
                    style: AppTextStyles.body.copyWith(color: AppColors.primaryMain)),
              ]),
            ),
          )
        else
          ...ticketTypes.asMap().entries.map((e) {
            final i = e.key;
            final t = e.value;
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.surfaceCard,
                borderRadius: AppRadius.lgBorderRadius,
                border: Border.all(color: AppColors.primaryMain, width: 1),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Expanded(
                    child: TextFormField(
                      controller: t['name'],
                      decoration: InputDecoration(
                        hintText: 'Ticket name (e.g. Regular GA)',
                        fillColor: AppColors.surfacePage,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: Icon(Icons.delete_outline, color: AppColors.errorMain),
                    onPressed: () => onRemove(i),
                  ),
                ]),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(child: _TicketField('Price', t['price']!, 'Rp 250.000')),
                  const SizedBox(width: 10),
                  Expanded(child: _TicketField('Quota', t['quota']!, '500')),
                ]),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(child: _TicketField('Min Buy', t['min']!, '1')),
                  const SizedBox(width: 10),
                  Expanded(child: _TicketField('Max Buy', t['max']!, '5')),
                ]),
              ]),
            );
          }),

        const SizedBox(height: 16),
        GestureDetector(
          onTap: onAdd,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.borderDefault),
              borderRadius: AppRadius.mdBorderRadius,
            ),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(Icons.add_circle_outline, color: AppColors.textMuted, size: 18),
              const SizedBox(width: 8),
              Text('Add another ticket type', style: AppTextStyles.body.copyWith(color: AppColors.textMuted)),
            ]),
          ),
        ),
      ]),
    );
  }
}

class _TicketField extends StatelessWidget {
  final String label;
  final TextEditingController ctrl;
  final String hint;
  const _TicketField(this.label, this.ctrl, this.hint);

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: AppTextStyles.caption),
      const SizedBox(height: 4),
      TextFormField(
        controller: ctrl,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(hintText: hint),
      ),
    ]);
  }
}