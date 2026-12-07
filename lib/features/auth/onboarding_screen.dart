import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/theme/app_icons.dart';

import '../../core/theme/motion.dart';
import '../../core/theme/tokens.dart';
import '../../core/theme/typography.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/pickers.dart';
import '../../core/widgets/pressable.dart';
import '../../data/repositories.dart';
import '../shell/home_shell.dart';

/// Roll number setup. Shown once after the first sign-in, and from Profile
/// (with [editing] true) to change it.
class OnboardingScreen extends StatefulWidget {
  final bool editing;
  const OnboardingScreen({super.key, this.editing = false});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

const programs = [
  'BAF', 'BAI', 'BAR', 'BAT', 'BBA', 'BBD', 'BCE', 'BCH', 'BCS', 'BCT', 'BDE', 'BDS', 'BEC', 'BEE', 'BEL', 'BEN',
  'BET', 'BFA', 'BID', 'BIR', 'BMC', 'BPH', 'BPY', 'BRG', 'BSE', 'BSI', 'BSM', 'BSO', 'ECE', 'EEE', 'ELC', 'MB4',
  'MBA', 'MSR', 'P12', 'PBM', 'PBS', 'PCE', 'PCH', 'PCS', 'PEC', 'PEE', 'PME', 'PMG', 'PMI', 'PMS', 'PMT', 'PPH',
  'PRG', 'R06', 'RAI', 'RBA', 'RBI', 'RBM', 'RBS', 'RCE', 'RCS', 'REC', 'REE', 'REL', 'RHI', 'RIR', 'RIS', 'RME',
  'RMG', 'RMI', 'RMS', 'RMT', 'RMV', 'RPH', 'RPM', 'RRG', 'RSE',
];

class _OnboardingScreenState extends State<OnboardingScreen> {
  String _session = 'FA';
  String? _program;
  final _year = TextEditingController();
  final _number = TextEditingController();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final roll = context.services.auth.currentUser?.rollNumber ?? '';
    final m = RegExp(r'^(SP|FA)(\d{2})-([A-Z0-9]{3})-(\d{3})$').firstMatch(roll);
    if (m != null) {
      _session = m[1]!;
      _year.text = m[2]!;
      _program = m[3];
      _number.text = m[4]!;
    }
    _year.addListener(_refresh);
    _number.addListener(_refresh);
  }

  void _refresh() => setState(() {});

  @override
  void dispose() {
    _year.dispose();
    _number.dispose();
    super.dispose();
  }

  bool get _valid => _year.text.length == 2 && _number.text.length == 3 && _program != null;
  String get _preview =>
      '$_session${_year.text.padRight(2, '_')}-${_program ?? '___'}-${_number.text.padRight(3, '_')}';

  void _done() {
    if (widget.editing) {
      Navigator.pop(context);
    } else {
      Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const HomeShell()), (_) => false);
    }
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      await context.services.auth.saveRollNumber(_preview);
      if (!mounted) return;
      showToast(context, 'Roll number saved');
      _done();
    } catch (e) {
      if (mounted) showToast(context, 'Couldn’t save. Please try again.', error: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final name = context.services.auth.currentUser?.firstName ?? 'there';
    return Scaffold(
      appBar: widget.editing
          ? AppBar(
              leading: Padding(
                padding: const EdgeInsets.only(left: 12),
                child: AppIconButton(
                    icon: PhosphorIconsBold.arrowLeft, label: 'Back', onPressed: () => Navigator.pop(context)),
              ),
            )
          : null,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
                children: [
                  if (!widget.editing) ...[
                    EntranceAnimation(
                      index: 0,
                      child: Text('Welcome, $name'.toUpperCase(), style: AppText.overline.copyWith(color: AppColors.purple)),
                    ),
                    const SizedBox(height: 10),
                  ],
                  EntranceAnimation(
                    index: 1,
                    child: Text(widget.editing ? 'Your roll number' : 'What’s your roll number?', style: AppText.headline),
                  ),
                  const SizedBox(height: 10),
                  EntranceAnimation(
                    index: 2,
                    child: Text(
                      'It shows next to the papers you share, so classmates know who saved them.',
                      style: AppText.body.copyWith(color: AppColors.gray600),
                    ),
                  ),
                  const SizedBox(height: 28),
                  EntranceAnimation(index: 3, child: _rollPreview()),
                  const SizedBox(height: 24),
                  EntranceAnimation(
                    index: 4,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Session', style: AppText.caption.copyWith(fontWeight: FontWeight.w700, color: AppColors.gray700)),
                        const SizedBox(height: 8),
                        _SessionToggle(value: _session, onChanged: (v) => setState(() => _session = v)),
                        const SizedBox(height: 20),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: _numberField('Year', _year, 2, '22')),
                            const SizedBox(width: 12),
                            Expanded(child: _numberField('Number', _number, 3, '053')),
                          ],
                        ),
                        const SizedBox(height: 20),
                        PickerField(
                          label: 'Program',
                          value: _program,
                          placeholder: 'e.g. BSE',
                          icon: PhosphorIconsRegular.graduationCap,
                          onTap: () async {
                            final p = await showSearchPicker(context,
                                title: 'Your program', items: programs, selected: _program, hint: 'Search code, e.g. BSE');
                            if (p != null) setState(() => _program = p);
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
              child: Column(
                children: [
                  AppButton(
                    label: widget.editing ? 'Save' : 'Save and continue',
                    trailingIcon: widget.editing ? null : PhosphorIconsBold.arrowRight,
                    onPressed: _valid ? _save : null,
                    loading: _saving,
                  ),
                  if (!widget.editing) ...[
                    const SizedBox(height: 4),
                    AppButton(label: 'Skip for now', variant: ButtonVariant.ghost, onPressed: _done, height: 48),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _rollPreview() => AnimatedContainer(
        duration: AppMotion.medium,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        decoration: BoxDecoration(
          gradient: _valid ? AppGradients.brand : AppGradients.brandSoft,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          boxShadow: _valid ? AppShadows.brandGlow : null,
        ),
        child: Row(
          children: [
            Icon(PhosphorIconsDuotone.identificationBadge, color: _valid ? AppColors.white : AppColors.purple, size: 28),
            const SizedBox(width: 14),
            Expanded(
              child: AnimatedDefaultTextStyle(
                duration: AppMotion.fast,
                style: AppText.title.copyWith(
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.2,
                  fontSize: 22,
                  color: _valid ? AppColors.white : AppColors.purple,
                ),
                child: Text(_preview),
              ),
            ),
            AnimatedScale(
              scale: _valid ? 1 : 0,
              duration: AppMotion.medium,
              curve: AppMotion.spring,
              child: const Icon(PhosphorIconsFill.checkCircle, color: AppColors.white),
            ),
          ],
        ),
      );

  Widget _numberField(String label, TextEditingController c, int len, String hint) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppText.caption.copyWith(fontWeight: FontWeight.w700, color: AppColors.gray700)),
          const SizedBox(height: 8),
          TextField(
            controller: c,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(len)],
            style: AppText.body.copyWith(fontWeight: FontWeight.w700, letterSpacing: 2),
            decoration: InputDecoration(hintText: hint),
          ),
        ],
      );
}

class _SessionToggle extends StatelessWidget {
  final String value;
  final ValueChanged<String> onChanged;
  const _SessionToggle({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: AppColors.gray100, borderRadius: BorderRadius.circular(AppRadius.pill)),
      child: Stack(
        children: [
          AnimatedAlign(
            duration: AppMotion.medium,
            curve: AppMotion.emphasized,
            alignment: value == 'FA' ? Alignment.centerLeft : Alignment.centerRight,
            child: FractionallySizedBox(
              widthFactor: 0.5,
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  boxShadow: AppShadows.card,
                ),
              ),
            ),
          ),
          Row(
            children: [
              for (final (code, label) in const [('FA', 'Fall (FA)'), ('SP', 'Spring (SP)')])
                Expanded(
                  child: Pressable(
                    onTap: () => onChanged(code),
                    semanticLabel: label,
                    child: Center(
                      child: Text(
                        label,
                        style: AppText.label.copyWith(color: value == code ? AppColors.ink : AppColors.gray600),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
