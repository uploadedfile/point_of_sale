import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:isar_community/isar.dart';

import '../../../app/theme.dart';
import '../../../core/database.dart';
import '../../../core/decimal_input_formatter.dart';
import '../data/app_setting.dart';
import '../data/backup_repository.dart';
import '../data/exchange_rate_repository.dart';
import '../data/exchange_rate.dart';
import '../../sales/data/sale.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repository = BackupRepository(ref.watch(isarProvider));

    return Scaffold(
      appBar: AppBar(title: const Text('Configuración')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.palette_outlined),
                    title: Text('Tema de la aplicación'),
                    subtitle: Text('Elige cómo se muestra la interfaz'),
                  ),
                  ValueListenableBuilder<ThemeMode>(
                    valueListenable: themeModeNotifier,
                    builder: (context, mode, _) {
                      return SegmentedButton<ThemeMode>(
                        segments: const [
                          ButtonSegment(
                            value: ThemeMode.system,
                            label: Text('Sistema'),
                            icon: Icon(Icons.devices_outlined),
                          ),
                          ButtonSegment(
                            value: ThemeMode.light,
                            label: Text('Claro'),
                            icon: Icon(Icons.light_mode_outlined),
                          ),
                          ButtonSegment(
                            value: ThemeMode.dark,
                            label: Text('Oscuro'),
                            icon: Icon(Icons.dark_mode_outlined),
                          ),
                        ],
                        selected: {mode},
                        showSelectedIcon: false,
                        onSelectionChanged: (selection) {
                          final selectedMode = selection.first;
                          final previousMode = themeModeNotifier.value;
                          themeModeNotifier.value = selectedMode;
                          _saveThemeMode(
                            context,
                            ref.read(isarProvider),
                            selectedMode,
                            previousMode,
                          );
                        },
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          FutureBuilder<ExchangeRate?>(
            future: ExchangeRateRepository(ref.watch(isarProvider))
                .activeRate(),
            builder: (context, snapshot) {
              final rate = snapshot.data;
              final subtitle = rate == null
                  ? 'Sin tasa configurada'
                  : '1 USD = ${rate.cupPerUsdMinor ~/ 100}.${(rate.cupPerUsdMinor % 100).toString().padLeft(2, '0')} CUP';
              return Card(
                child: ListTile(
                  leading: const Icon(Icons.currency_exchange),
                  title: const Text('Tasa CUP/USD'),
                  subtitle: Text(subtitle),
                  trailing: const Icon(Icons.edit_outlined),
                  onTap: () =>
                      _editExchangeRate(context, ref.watch(isarProvider)),
                ),
              );
            },
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.upload_file),
              title: const Text('Crear respaldo'),
              subtitle: const Text('Exportar todas las colecciones como JSON'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _export(context, repository),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.table_view),
              title: const Text('Exportar CSV'),
              subtitle: const Text('Ventas, estados y montos'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _exportCsv(context, ref.watch(isarProvider)),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.restore),
              title: const Text('Restaurar respaldo'),
              subtitle: const Text(
                'Crear copia de seguridad antes de reemplazar',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _import(context, repository),
            ),
          ),
          const Card(
            child: ListTile(
              leading: Icon(Icons.info_outline),
              title: Text('Formato compatible'),
              subtitle: Text('Schema v1 · Datos locales completos'),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _saveThemeMode(
    BuildContext context,
    Isar isar,
    ThemeMode mode,
    ThemeMode previousMode,
  ) async {
    final value = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };

    try {
      await isar.writeTxn(() async {
        final existing = await isar.appSettings
            .filter()
            .keyEqualTo('themeMode')
            .findFirst();
        final setting = existing ?? (AppSetting()..key = 'themeMode');
        setting
          ..value = value
          ..updatedAt = DateTime.now();
        await isar.appSettings.put(setting);
      });
    } catch (error) {
      if (themeModeNotifier.value == mode) {
        themeModeNotifier.value = previousMode;
      }
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('No se pudo guardar el tema: $error')),
        );
      }
    }
  }

  Future<void> _editExchangeRate(BuildContext context, dynamic isar) async {
    final controller = TextEditingController();
    final repository = ExchangeRateRepository(isar);
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Configurar tasa'),
          content: TextField(
            controller: controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: const [PositiveDecimalInputFormatter()],
            decoration: const InputDecoration(labelText: 'CUP por 1 USD'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Guardar'),
            ),
          ],
        );
      },
    );

    if (saved != true) return;
    final normalized = controller.text.trim().replaceAll(',', '.');
    final parts = normalized.split('.');
    final major = int.tryParse(parts.first) ?? 0;
    final minor = parts.length > 1
        ? int.tryParse(parts[1].padRight(2, '0').substring(0, 2)) ?? 0
        : 0;

    try {
      await repository.save(major * 100 + minor);
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Tasa actualizada')));
      }
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error.toString().replaceFirst('ArgumentError: ', '')),
          ),
        );
      }
    }
  }

  Future<void> _exportCsv(BuildContext context, Isar isar) async {
    try {
      final sales = await isar.sales.where().findAll();
      sales.sort((a, b) => b.createdAt.compareTo(a.createdAt));

      final buffer = StringBuffer()
        ..writeln(
          'numero,fecha,estado,total_minor,pagado_minor,pendiente_minor,cliente_id',
        );
      for (final sale in sales) {
        final status = sale.status == 1
            ? 'cancelada'
            : sale.paymentStatus == 0
            ? 'pagada'
            : sale.paymentStatus == 1
            ? 'parcial'
            : 'pendiente';
        buffer.writeln(
          '${sale.number},${sale.createdAt.toIso8601String()},$status,'
          '${sale.totalMinor},${sale.paidMinor},${sale.totalMinor - sale.paidMinor},${sale.customerId ?? ''}',
        );
      }

      final directory = await getApplicationSupportDirectory();
      final file = File(
        '${directory.path}/ventas_${DateTime.now().microsecondsSinceEpoch}.csv',
      );
      await file.writeAsString(buffer.toString());
      await SharePlus.instance.share(
        ShareParams(
          text: 'Exportación CSV de ventas',
          files: [XFile(file.path)],
        ),
      );

      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('CSV generado')));
      }
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.toString())));
      }
    }
  }

  Future<void> _export(
    BuildContext context,
    BackupRepository repository,
  ) async {
    try {
      final json = await repository.exportJson();
      final directory = await getApplicationSupportDirectory();
      final file = File(
        '${directory.path}/point_of_sale_backup_${DateTime.now().microsecondsSinceEpoch}.json',
      );
      await file.writeAsString(json);

      await SharePlus.instance.share(
        ShareParams(
          text: 'Respaldo de Control de Ventas',
          files: [XFile(file.path)],
        ),
      );

      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Respaldo generado')));
      }
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.toString())));
      }
    }
  }

  Future<void> _import(
    BuildContext context,
    BackupRepository repository,
  ) async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['json'],
    );
    if (result.isEmpty || result.single.path == null) return;

    final json = await File(result.single.path!).readAsString();

    try {
      await repository.validate(json);
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Respaldo inválido: $error')));
      }
      return;
    }

    if (!context.mounted) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Restaurar respaldo'),
          content: const Text(
            'Los datos actuales serán reemplazados. Se creará una copia de seguridad antes de continuar.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Restaurar'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    try {
      await repository.restore(json);
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Respaldo restaurado')));
      }
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('No se pudo restaurar: $error')));
      }
    }
  }
}
