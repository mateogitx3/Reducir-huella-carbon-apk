import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/emission_category.dart';
import '../../models/emission_report.dart';
import '../../services/carbon_calculator.dart';

class DashboardView extends StatefulWidget {
  const DashboardView({
    required this.report,
    required this.calculator,
    super.key,
  });

  final EmissionReport report;
  final CarbonCalculator calculator;

  @override
  State<DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<DashboardView> {
  late EmissionDomain _selectedDomain;
  double _efficiency = 20;
  late final NumberFormat _numberFormat;

  @override
  void initState() {
    super.initState();
    _selectedDomain = EmissionDomain.itInfrastructure;
    _numberFormat = NumberFormat.compact(locale: 'es');
  }

  @override
  Widget build(BuildContext context) {
    final report = widget.report;
    final total = report.totalKgCo2e;
    final domainTotals = report.totalByDomain;
    final scopeEntries = report.totalByScope.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final reduction = widget.calculator.simulateReduction(
      domain: _selectedDomain,
      efficiencyGain: (_efficiency / 100).clamp(0, 1),
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      children: [
        _SummaryHero(
          totalKgCo2e: total,
          numberFormat: _numberFormat,
        ),
        const SizedBox(height: 20),
        const _SectionTitle(
          title: 'Dominios prioritarios',
          subtitle:
              'Identifica dónde enfocar iniciativas de eficiencia energética.',
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 16,
          runSpacing: 16,
          children: EmissionDomain.values.map((domain) {
            final value = domainTotals[domain] ?? 0;
            final share = total == 0 ? 0.0 : (value / total * 100);
            return _DomainCard(
              domain: domain,
              valueKgCo2e: value,
              share: share,
              numberFormat: _numberFormat,
              isSelected: domain == _selectedDomain,
              onTap: () => setState(() => _selectedDomain = domain),
            );
          }).toList(),
        ),
        const SizedBox(height: 24),
        const _SectionTitle(
          title: 'Simular ahorro potencial',
          subtitle: 'Elige un dominio y ajusta el porcentaje esperado de mejora.',
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DropdownButtonFormField<EmissionDomain>(
                  decoration: const InputDecoration(
                    labelText: 'Dominio',
                  ),
                  initialValue: _selectedDomain,
                  items: EmissionDomain.values
                      .map(
                        (domain) => DropdownMenuItem(
                          value: domain,
                          child: Text(domain.label),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _selectedDomain = value);
                    }
                  },
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Eficiencia esperada'),
                    Text('${_efficiency.toStringAsFixed(0)}%'),
                  ],
                ),
                Slider(
                  value: _efficiency,
                  min: 0,
                  max: 60,
                  divisions: 12,
                  label: '${_efficiency.toStringAsFixed(0)}%',
                  onChanged: (value) {
                    setState(() => _efficiency = value);
                  },
                ),
                const SizedBox(height: 12),
                Text(
                  'Ahorro potencial: ${_numberFormat.format(reduction)} kgCO2e',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Equivalente a ${(reduction / 1000).toStringAsFixed(2)} tonCO2e',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        const _SectionTitle(
          title: 'Hotspots por alcance',
          subtitle:
              'Actividades específicas que concentran la mayor cantidad de emisiones.',
        ),
        const SizedBox(height: 12),
        if (scopeEntries.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                'Aún no hay datos suficientes para identificar hotspots por alcance.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
          )
        else
          Card(
            child: Column(
              children: scopeEntries.map((entry) {
                return ListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                  title: Text(entry.key.label),
                  subtitle: Text(
                    '${_numberFormat.format(entry.value)} kgCO2e acumulados',
                  ),
                  leading: const Icon(Icons.local_fire_department_outlined),
                );
              }).toList(),
            ),
          ),
      ],
    );
  }
}

class _SummaryHero extends StatelessWidget {
  const _SummaryHero({
    required this.totalKgCo2e,
    required this.numberFormat,
  });

  final double totalKgCo2e;
  final NumberFormat numberFormat;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF66BB6A), Color(0xFF2E7D32)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Huella mensual estimada',
            style: theme.textTheme.titleMedium?.copyWith(
              color: Colors.white70,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            '${numberFormat.format(totalKgCo2e)} kgCO2e',
            style: theme.textTheme.displaySmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Objetivo recomendado: reducir 15% en los próximos 3 meses.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }
}

class _DomainCard extends StatelessWidget {
  const _DomainCard({
    required this.domain,
    required this.valueKgCo2e,
    required this.share,
    required this.numberFormat,
    required this.isSelected,
    required this.onTap,
  });

  final EmissionDomain domain;
  final double valueKgCo2e;
  final double share;
  final NumberFormat numberFormat;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = _domainColor(domain);
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 260,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.12) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? color : Colors.transparent,
            width: 2,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: color.withOpacity(0.15),
                  foregroundColor: color,
                  child: Icon(_domainIcon(domain)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    domain.label,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              '${numberFormat.format(valueKgCo2e)} kgCO2e',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            Text(
              '${share.toStringAsFixed(1)}% del total',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.black.withOpacity(0.6),
                  ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _domainIcon(EmissionDomain domain) {
    switch (domain) {
      case EmissionDomain.itInfrastructure:
        return Icons.cloud_outlined;
      case EmissionDomain.softwareLifecycle:
        return Icons.code_outlined;
      case EmissionDomain.runtimeOperations:
        return Icons.speed_outlined;
    }
  }

  Color _domainColor(EmissionDomain domain) {
    switch (domain) {
      case EmissionDomain.itInfrastructure:
        return const Color(0xFF2E7D32);
      case EmissionDomain.softwareLifecycle:
        return const Color(0xFF388E3C);
      case EmissionDomain.runtimeOperations:
        return const Color(0xFF66BB6A);
    }
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.black.withOpacity(0.6),
              ),
        ),
      ],
    );
  }
}
