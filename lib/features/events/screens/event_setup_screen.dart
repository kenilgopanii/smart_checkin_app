// lib/features/events/screens/event_setup_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../providers/event_setup_provider.dart';

class EventSetupScreen extends ConsumerStatefulWidget {
  const EventSetupScreen({super.key});

  @override
  ConsumerState<EventSetupScreen> createState() => _EventSetupScreenState();
}

class _EventSetupScreenState extends ConsumerState<EventSetupScreen> {
  final _formKey        = GlobalKey<FormState>();
  final _nameCtrl       = TextEditingController();
  final _capacityCtrl   = TextEditingController();
  final _descriptionCtrl = TextEditingController();
  final _venueCtrl      = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _capacityCtrl.dispose();
    _descriptionCtrl.dispose();
    _venueCtrl.dispose();
    super.dispose();
  }

  // ── Date picker ──────────────────────────────────────────────
  Future<void> _pickDate() async {
    final notifier = ref.read(eventSetupProvider.notifier);
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.dark(
            primary: AppColors.primary,
            onPrimary: Colors.white,
            surface: AppColors.surfaceVariant,
            onSurface: AppColors.textPrimary,
          ),
          dialogBackgroundColor: AppColors.surface,
        ),
        child: child!,
      ),
    );
    if (picked != null) notifier.setDate(picked);
  }

  // ── Time picker ──────────────────────────────────────────────
  Future<void> _pickTime() async {
    final notifier = ref.read(eventSetupProvider.notifier);
    final picked = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 10, minute: 0),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.dark(
            primary: AppColors.primary,
            onPrimary: Colors.white,
            surface: AppColors.surfaceVariant,
            onSurface: AppColors.textPrimary,
          ),
          dialogBackgroundColor: AppColors.surface,
        ),
        child: child!,
      ),
    );
    if (picked != null) notifier.setTime(picked);
  }

  // ── Save ─────────────────────────────────────────────────────
  Future<void> _save() async {
    // Sync text fields to provider before saving
    ref.read(eventSetupProvider.notifier).setEventName(_nameCtrl.text);
    ref.read(eventSetupProvider.notifier).setCapacity(_capacityCtrl.text);

    if (!_formKey.currentState!.validate()) return;

    final ok = await ref.read(eventSetupProvider.notifier).saveEvent();

    if (!mounted) return;
    if (ok) {
      _showSnack('✅ Event created successfully!', AppColors.success);
      await Future.delayed(const Duration(milliseconds: 800));
      if (mounted) Navigator.of(context).pop(true);
    } else {
      final err = ref.read(eventSetupProvider).errorMessage ?? 'Unknown error';
      _showSnack('❌ $err', AppColors.error);
    }
  }

  void _showSnack(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: const TextStyle(fontFamily: 'Poppins')),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────
  // BUILD
  // ─────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final state    = ref.watch(eventSetupProvider);
    final notifier = ref.read(eventSetupProvider.notifier);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              color: AppColors.textPrimary, size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text('Create Event',
            style: TextStyle(
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
                fontSize: 18)),
        actions: [
          TextButton(
            onPressed: () {
              notifier.resetForm();
              _nameCtrl.clear();
              _capacityCtrl.clear();
              _descriptionCtrl.clear();
              _venueCtrl.clear();
            },
            child: const Text('Reset',
                style: TextStyle(
                    color: AppColors.textSecondary,
                    fontFamily: 'Poppins',
                    fontSize: 13)),
          ),
        ],
      ),

      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Header card ──────────────────────────────
                _HeaderCard().animate().fadeIn(duration: 400.ms).slideY(begin: -0.2),
                const SizedBox(height: 24),

                // ── Event Name ───────────────────────────────
                _SectionLabel(label: 'Event Details'),
                const SizedBox(height: 12),
                _buildField(
                  controller: _nameCtrl,
                  label: 'Event Name',
                  hint: 'e.g. Annual Tech Fest 2025',
                  icon: Icons.event_rounded,
                  onChanged: notifier.setEventName,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty)
                      return 'Event name is required';
                    if (v.trim().length < 3)
                      return 'Must be at least 3 characters';
                    return null;
                  },
                ).animate().fadeIn(delay: 100.ms, duration: 400.ms).slideX(begin: -0.1),

                const SizedBox(height: 16),

                // ── Venue ────────────────────────────────────
                _buildField(
                  controller: _venueCtrl,
                  label: 'Venue (optional)',
                  hint: 'e.g. Main Auditorium',
                  icon: Icons.location_on_rounded,
                  validator: null,
                ).animate().fadeIn(delay: 150.ms, duration: 400.ms).slideX(begin: -0.1),

                const SizedBox(height: 16),

                // ── Description ───────────────────────────────
                _buildField(
                  controller: _descriptionCtrl,
                  label: 'Description (optional)',
                  hint: 'Brief event description...',
                  icon: Icons.notes_rounded,
                  maxLines: 3,
                  validator: null,
                ).animate().fadeIn(delay: 180.ms, duration: 400.ms).slideX(begin: -0.1),

                const SizedBox(height: 28),

                // ── Date & Time ───────────────────────────────
                _SectionLabel(label: 'Schedule'),
                const SizedBox(height: 12),

                Row(children: [
                  Expanded(
                    child: _PickerTile(
                      icon: Icons.calendar_today_rounded,
                      label: 'Date',
                      value: state.formattedDate,
                      hasValue: state.hasDate,
                      onTap: _pickDate,
                      isError: !state.hasDate && state.errorMessage != null,
                    ).animate().fadeIn(delay: 220.ms, duration: 400.ms),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _PickerTile(
                      icon: Icons.access_time_rounded,
                      label: 'Time',
                      value: state.formattedTime,
                      hasValue: state.hasTime,
                      onTap: _pickTime,
                    ).animate().fadeIn(delay: 260.ms, duration: 400.ms),
                  ),
                ]),

                // Date error hint
                if (!state.hasDate && state.errorMessage?.contains('date') == true)
                  Padding(
                    padding: const EdgeInsets.only(top: 6, left: 4),
                    child: Text('Please select a date',
                        style: const TextStyle(
                            color: AppColors.error,
                            fontSize: 12,
                            fontFamily: 'Poppins')),
                  ),

                const SizedBox(height: 28),

                // ── Capacity ──────────────────────────────────
                _SectionLabel(label: 'Capacity'),
                const SizedBox(height: 12),

                _buildField(
                  controller: _capacityCtrl,
                  label: 'Maximum Capacity',
                  hint: 'e.g. 200',
                  icon: Icons.people_rounded,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  onChanged: notifier.setCapacity,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty)
                      return 'Capacity is required';
                    final n = int.tryParse(v.trim());
                    if (n == null || n < 1) return 'Enter a number ≥ 1';
                    if (n > 100000) return 'Value too large';
                    return null;
                  },
                ).animate().fadeIn(delay: 300.ms, duration: 400.ms).slideX(begin: -0.1),

                const SizedBox(height: 8),

                // Capacity hint chips
                _CapacityChips(
                  onSelect: (v) {
                    _capacityCtrl.text = v.toString();
                    notifier.setCapacity(v.toString());
                  },
                ).animate().fadeIn(delay: 340.ms, duration: 400.ms),

                const SizedBox(height: 32),

                // ── Global error banner ───────────────────────
                if (state.errorMessage != null)
                  _ErrorBanner(message: state.errorMessage!)
                      .animate()
                      .shake(duration: 400.ms)
                      .fadeIn(),

                if (state.errorMessage != null) const SizedBox(height: 16),

                // ── Save button ───────────────────────────────
                _SaveButton(
                  isLoading: state.isLoading,
                  onPressed: _save,
                ).animate().fadeIn(delay: 400.ms, duration: 400.ms).slideY(begin: 0.2),

                const SizedBox(height: 16),

                // Summary preview when valid
                if (state.hasDate && state.hasCapacity &&
                    state.eventName.trim().length >= 3)
                  _SummaryCard(state: state)
                      .animate()
                      .fadeIn(duration: 300.ms)
                      .slideY(begin: 0.1),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Input field builder ──────────────────────────────────────
  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    String? Function(String?)? validator,
    void Function(String)? onChanged,
    TextInputType keyboardType = TextInputType.text,
    List<TextInputFormatter>? inputFormatters,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      maxLines: maxLines,
      style: const TextStyle(
          color: AppColors.textPrimary, fontFamily: 'Poppins', fontSize: 14),
      onChanged: onChanged,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, color: AppColors.primary, size: 20),
        filled: true,
        fillColor: AppColors.surfaceVariant,
        labelStyle: const TextStyle(
            color: AppColors.textSecondary, fontFamily: 'Poppins', fontSize: 13),
        hintStyle: const TextStyle(
            color: AppColors.textHint, fontFamily: 'Poppins', fontSize: 13),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.glassBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.glassBorder, width: 0.8),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.error, width: 2),
        ),
        errorStyle: const TextStyle(
            color: AppColors.error, fontFamily: 'Poppins', fontSize: 11),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Sub-widgets
// ─────────────────────────────────────────────────────────────

class _HeaderCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF2D1B69), Color(0xFF11111F)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.glassBorder, width: 0.8),
      ),
      child: Row(children: [
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.4), width: 1),
          ),
          child: const Icon(Icons.add_circle_outline_rounded,
              color: AppColors.primary, size: 26),
        ),
        const SizedBox(width: 16),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('New Event',
                  style: TextStyle(
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w700,
                      fontSize: 18,
                      color: AppColors.textPrimary)),
              SizedBox(height: 4),
              Text('Fill in the details to create your event',
                  style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 12,
                      color: AppColors.textSecondary)),
            ],
          ),
        ),
      ]),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Container(
        width: 3, height: 16,
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
      const SizedBox(width: 8),
      Text(label,
          style: const TextStyle(
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w600,
              fontSize: 13,
              color: AppColors.textSecondary,
              letterSpacing: 0.8)),
    ]);
  }
}

class _PickerTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool hasValue;
  final bool isError;
  final VoidCallback onTap;

  const _PickerTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.hasValue,
    required this.onTap,
    this.isError = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isError
                ? AppColors.error
                : hasValue
                    ? AppColors.primary
                    : AppColors.glassBorder,
            width: hasValue ? 1.5 : 0.8,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Icon(icon,
                  color: hasValue ? AppColors.primary : AppColors.textHint,
                  size: 18),
              const SizedBox(width: 6),
              Text(label,
                  style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 11,
                      color: AppColors.textSecondary)),
              const Spacer(),
              Icon(Icons.chevron_right_rounded,
                  color: AppColors.textHint, size: 16),
            ]),
            const SizedBox(height: 8),
            Text(value,
                style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: hasValue ? AppColors.textPrimary : AppColors.textHint)),
          ],
        ),
      ),
    );
  }
}

class _CapacityChips extends StatelessWidget {
  final void Function(int) onSelect;
  const _CapacityChips({required this.onSelect});

  @override
  Widget build(BuildContext context) {
    const presets = [50, 100, 200, 500];
    return Wrap(
      spacing: 8,
      children: presets.map((v) => GestureDetector(
        onTap: () => onSelect(v),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.3), width: 0.8),
          ),
          child: Text('$v',
              style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 12,
                  color: AppColors.primary,
                  fontWeight: FontWeight.w500)),
        ),
      )).toList(),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  final String message;
  const _ErrorBanner({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
            color: AppColors.error.withValues(alpha: 0.4), width: 0.8),
      ),
      child: Row(children: [
        const Icon(Icons.error_outline_rounded,
            color: AppColors.error, size: 18),
        const SizedBox(width: 10),
        Expanded(
          child: Text(message,
              style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 13,
                  color: AppColors.error)),
        ),
      ]),
    );
  }
}

class _SaveButton extends StatelessWidget {
  final bool isLoading;
  final VoidCallback onPressed;
  const _SaveButton({required this.isLoading, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.5),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 0,
        ),
        child: isLoading
            ? const SizedBox(
                width: 22, height: 22,
                child: CircularProgressIndicator(
                    color: Colors.white, strokeWidth: 2.5))
            : const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.check_circle_outline_rounded,
                      color: Colors.white, size: 20),
                  SizedBox(width: 10),
                  Text('Save Event',
                      style: TextStyle(
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                          color: Colors.white)),
                ],
              ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final EventSetupState state;
  const _SummaryCard({required this.state});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.accent.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
            color: AppColors.accent.withValues(alpha: 0.3), width: 0.8),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Row(children: [
          Icon(Icons.preview_rounded, color: AppColors.accent, size: 16),
          SizedBox(width: 6),
          Text('Preview',
              style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.accent)),
        ]),
        const SizedBox(height: 10),
        _row(Icons.event_rounded, state.eventName.trim()),
        _row(Icons.calendar_today_rounded,
            '${state.formattedDate}  ${state.formattedTime}'),
        _row(Icons.people_rounded, '${state.maxCapacity} max attendees'),
      ]),
    );
  }

  Widget _row(IconData icon, String text) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(children: [
      Icon(icon, size: 14, color: AppColors.textSecondary),
      const SizedBox(width: 8),
      Expanded(
        child: Text(text,
            style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 12,
                color: AppColors.textPrimary)),
      ),
    ]),
  );
}
