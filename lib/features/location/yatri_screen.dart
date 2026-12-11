import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/providers.dart';
import '../../app/session.dart';
import '../../app/tabs.dart';
import '../../app/theme.dart';
import '../../widgets/app_page.dart';
import '../../widgets/common.dart';
import 'pilot_map.dart';
import 'device_sharing.dart';
import 'service.dart';

class YatriKendraScreen extends ConsumerStatefulWidget {
  const YatriKendraScreen({super.key});
  @override
  ConsumerState<YatriKendraScreen> createState() => _YatriKendraState();
}

class _YatriKendraState extends ConsumerState<YatriKendraScreen> {
  static const channel = MethodChannel('kumbh/sharing');
  final android = !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
  bool showMap = true,
      busy = false,
      locating = false,
      navigating = false,
      shareBusy = false;
  LatLng? origin, focus;
  double? accuracy;
  DateTime? captured;
  bool manual = false;
  String? target, selected;
  Json? route;
  List<LatLng> line = [];
  String issue = '';
  Map<dynamic, dynamic> share = {};
  Timer? statusTimer;
  StreamSubscription<Position>? gps;
  int generation = 0;
  bool get hi => Localizations.localeOf(context).languageCode == 'hi';

  @override
  void initState() {
    super.initState();
    if (android) {
      status();
      statusTimer = Timer.periodic(const Duration(seconds: 3), (_) => status());
    }
  }

  Future<void> status() async {
    try {
      final next = await channel.invokeMapMethod('status');
      if (!mounted || next == null) return;
      if (next['state'] == 'off' && share['state'] == 'error') return;
      if (!mapEquals(next, share)) {
        setState(() => share = next);
      }
    } on PlatformException {
      /* A subsequent status check retries. */
    }
  }

  @override
  void dispose() {
    gps?.cancel();
    statusTimer?.cancel();
    super.dispose();
  }

  Future<bool> permission() async {
    if (!await Geolocator.isLocationServiceEnabled()) return false;
    var p = await Geolocator.checkPermission();
    if (p == LocationPermission.denied) {
      p = await Geolocator.requestPermission();
    }
    return p == LocationPermission.always || p == LocationPermission.whileInUse;
  }

  bool fresh(Position p) =>
      DateTime.now().difference(p.timestamp).abs() <
      const Duration(seconds: 45);
  void accept(Position p) {
    if (!mounted || manual) return;
    if (!fresh(p) || p.accuracy > 50 || p.accuracy <= 0) {
      setState(() {
        issue = 'weak';
        accuracy = p.accuracy;
        origin = null;
        captured = null;
        route = null;
        line = [];
        generation++;
        busy = false;
      });
      return;
    }
    final pos = LatLng(p.latitude, p.longitude);
    final previous = origin;
    setState(() {
      origin = pos;
      captured = p.timestamp;
      accuracy = p.accuracy;
      issue = '';
      if (previous == null) focus = pos;
    });
    if (navigating &&
        !busy &&
        (route == null ||
            previous == null ||
            const Distance()(previous, pos) > 8)) {
      unawaited(fetchRoute());
    }
  }

  Future<bool> locate() async {
    if (locating) return false;
    setState(() {
      locating = true;
      manual = false;
    });
    try {
      if (!await permission()) throw StateError('permission');
      final p = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 18),
        ),
      );
      if (!mounted || manual) return false;
      accept(p);
      await gps?.cancel();
      if (!mounted || manual) return false;
      gps =
          Geolocator.getPositionStream(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.high,
              distanceFilter: 5,
            ),
          ).listen(
            accept,
            onError: (_) {
              if (mounted) {
                setState(() {
                  origin = null;
                  captured = null;
                  route = null;
                  line = [];
                  issue = 'gps';
                  generation++;
                  busy = false;
                });
              }
            },
          );
      return origin != null;
    } catch (_) {
      if (mounted) {
        setState(() {
          origin = null;
          route = null;
          line = [];
          issue = 'gps';
        });
      }
      return false;
    } finally {
      if (mounted) setState(() => locating = false);
    }
  }

  Future<void> directions(String? id) async {
    target = id;
    navigating = false;
    if ((origin == null ||
            (!manual &&
                (captured == null ||
                    DateTime.now().difference(captured!).inSeconds > 45))) &&
        !await locate()) {
      return;
    }
    if (!mounted) return;
    navigating = true;
    await fetchRoute(checkFreshness: !manual);
  }

  Future<void> fetchRoute({bool checkFreshness = false}) async {
    final from = origin;
    if (from == null) return;
    final epoch = ++generation;
    setState(() => busy = true);
    try {
      if (checkFreshness &&
          !manual &&
          (captured == null ||
              DateTime.now().difference(captured!).inSeconds > 45)) {
        throw StateError('old fix');
      }
      final value = await RoomApi.call(
        'route',
        method: 'POST',
        data: {
          'lat': from.latitude,
          'lng': from.longitude,
          'destination': target,
        },
      );
      if (!mounted || epoch != generation) return;
      final points = <LatLng>[];
      for (final step in objects(value['steps'])) {
        for (final p in step['points'] as List) {
          points.add(
            LatLng((p[0] as num).toDouble(), (p[1] as num).toDouble()),
          );
        }
      }
      setState(() {
        route = value;
        selected = value['destination'];
        line = points;
        showMap = true;
        issue = '';
      });
    } catch (_) {
      if (mounted && epoch == generation) {
        setState(() {
          issue = 'route';
          route = null;
          line = [];
        });
      }
    } finally {
      if (mounted && epoch == generation) setState(() => busy = false);
    }
  }

  void cancelRoute() {
    generation++;
    navigating = false;
    busy = false;
    route = null;
    line = [];
  }

  Future<void> sharing() async {
    final l = context.l;
    final active = share['code'] != null || share['state'] == 'starting';
    if (!active) {
      final consent = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(l.shareLocation),
          content: Text(l.shareExplain),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l.closeMap),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l.shareLocation),
            ),
          ],
        ),
      );
      if (consent != true || !mounted) return;
    }
    setState(() {
      shareBusy = true;
      if (!active) share = {'state': 'starting'};
    });
    try {
      if (active) {
        await channel.invokeMethod('stop');
      } else {
        if (!await permission() ||
            await channel.invokeMethod<bool>('notifications') != true) {
          throw StateError('permission');
        }
        if (!mounted) return;
        final session = ref.read(sessionProvider);
        await startDeviceSharing(
          hindi: hi,
          named: session.account?.role == 'yatri',
          token: ref.read(sessionProvider.notifier).token,
        );
      }
      await status();
    } catch (_) {
      if (mounted) setState(() => share = {'state': 'error'});
    } finally {
      if (mounted) setState(() => shareBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final dir = ref.watch(directoryProvider).value;
    ref.listen(directoryProvider, (old, next) {
      final prev = old?.value;
      final curr = next.value;
      if (!navigating || curr == null || prev == curr) return;
      final dest = curr.centres.where((k) => k.id == selected).firstOrNull;
      if (!curr.online) {
        if (dest != null && (!dest.open || !dest.verified)) {
          setState(() {
            generation++;
            busy = false;
            route = null;
            line = [];
            issue = 'route';
          });
        }
        return;
      }
      if (prev?.online != true || prev?.signature != curr.signature) {
        unawaited(fetchRoute());
      }
    });
    final entries = dir?.centres ?? [];
    final found = ref.watch(publicFoundProvider);
    final state = share['state'];
    final active = share['code'] != null || state == 'starting';
    final chosen = entries.where((k) => k.id == selected).firstOrNull;
    final steps = objects(route?['steps']);
    final hasRoute =
        route != null &&
        chosen != null &&
        chosen.open &&
        chosen.verified &&
        dir?.online == true;
    final dirNote = dir == null
        ? null
        : !dir.online
        ? (dir.sample ? l.sampleDirectory : l.cachedDirectory)
        : (entries.isNotEmpty && entries.every((k) => !k.verified)
              ? l.liveUnverifiedDirectory
              : null);
    return AppPage(
      tab: AppTab.pkendra,
      child: Gapped(
        children: [
          PageTitle(l.pkTitle),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              SegmentedButton<bool>(
                segments: [
                  ButtonSegment(
                    value: true,
                    icon: const Icon(Icons.map_outlined),
                    label: Text(l.mapView),
                  ),
                  ButtonSegment(
                    value: false,
                    icon: const Icon(Icons.list),
                    label: Text(l.listView),
                  ),
                ],
                selected: {showMap},
                onSelectionChanged: (s) => setState(() => showMap = s.first),
              ),
              OutlinedButton.icon(
                onPressed: () async {
                  try {
                    if (!await launchUrl(Uri.parse('tel:112')) &&
                        context.mounted) {
                      toast(context, '112');
                    }
                  } catch (_) {
                    if (context.mounted) toast(context, '112');
                  }
                },
                icon: const Icon(Icons.call),
                label: Text(l.pkCall),
              ),
            ],
          ),
          if (dir == null) const LinearProgressIndicator(),
          Row(
            spacing: 8,
            children: [
              Expanded(
                child: dirNote == null
                    ? const SizedBox.shrink()
                    : Text(dirNote),
              ),
              IconButton(
                tooltip: l.refreshMap,
                onPressed: () => ref.invalidate(directoryProvider),
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
          if (showMap)
            SizedBox(
              height: (MediaQuery.sizeOf(context).height * .34).clamp(
                180.0,
                340.0,
              ),
              child: PilotMap(
                pins: [
                  for (final k in entries)
                    MapPin(
                      k.point,
                      k.name(hi),
                      Icons.store_mall_directory,
                      k.verified
                          ? (k.open ? Colors.teal : Colors.grey)
                          : Colors.brown,
                      tap: () => setState(() {
                        cancelRoute();
                        selected = k.id;
                        focus = k.point;
                      }),
                    ),
                  if (origin != null)
                    MapPin(
                      origin!,
                      manual ? l.manualOrigin : l.myLocation,
                      Icons.my_location,
                      Colors.blue,
                    ),
                ],
                focus: focus,
                accuracy: accuracy,
                radiusAt: origin,
                line: hasRoute ? line : const [],
                fitRoute: hasRoute,
              ),
            ),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              FilledButton.icon(
                onPressed: busy || locating ? null : () => directions(null),
                icon: const Icon(Icons.directions_walk),
                label: Text(l.nearestWalk),
              ),
              OutlinedButton.icon(
                onPressed: locating ? null : locate,
                icon: const Icon(Icons.my_location),
                label: Text(l.myLocation),
              ),
              if (dir != null && dir.nodes.isNotEmpty)
                PopupMenuButton<Json>(
                  tooltip: l.manualOrigin,
                  onSelected: (n) {
                    gps?.cancel();
                    setState(() {
                      cancelRoute();
                      manual = true;
                      accuracy = null;
                      issue = '';
                      origin = positionOf(n);
                      focus = origin;
                    });
                  },
                  itemBuilder: (_) => [
                    for (final n in dir.nodes)
                      PopupMenuItem(
                        value: n,
                        child: Text(n[hi ? 'name' : 'nameEn']),
                      ),
                  ],
                  child: Chip(label: Text(l.manualOrigin)),
                ),
            ],
          ),
          if (busy || locating) const LinearProgressIndicator(),
          if (accuracy != null)
            Text('${l.accuracyLabel} ±${accuracy!.round()} ${l.metreUnit}'),
          if (issue.isNotEmpty)
            Text(switch (issue) {
              'weak' => l.weakGps,
              'gps' => l.gpsUnavailable,
              _ => l.noRoute,
            }),
          if (chosen != null && showMap)
            ListTile(
              title: Text(chosen.name(hi)),
              subtitle: Text(chosen.landmark(hi)),
              trailing: IconButton(
                tooltip: l.walkingDirections,
                onPressed: chosen.verified && chosen.open && !busy
                    ? () => directions(chosen.id)
                    : null,
                icon: const Icon(Icons.directions_walk),
              ),
            ),
          if (hasRoute)
            KpCard(
              child: Gapped(
                children: [
                  Text(
                    '${chosen.name(hi)} · ${route!['metres']} ${l.metreUnit} · ${((route!['seconds'] as num) / 60).ceil()} ${l.minuteUnit}',
                    style: context.text.titleLarge,
                  ),
                  Text(l.routeStart(route!['start'][hi ? 'name' : 'nameEn'])),
                  if (steps.isEmpty) Text(l.arrivedAt),
                  for (final s in steps)
                    Text(
                      l.walkingStep(
                        s['metres'],
                        s[hi ? 'name' : 'nameEn'],
                        s[hi ? 'to' : 'toEn'],
                      ),
                    ),
                  TextButton(
                    onPressed: () => setState(cancelRoute),
                    child: Text(l.clearRoute),
                  ),
                ],
              ),
            ),
          if (android)
            KpCard(
              child: Gapped(
                children: [
                  if (share['code'] != null)
                    SelectableText('${l.assistanceCode}  ${share['code']}'),
                  if (share['expires'] != null)
                    Text(
                      '${l.untilTime} ${clockTime(DateTime.fromMillisecondsSinceEpoch(share['expires']))}',
                    ),
                  if ([
                    'starting',
                    'waiting',
                    'delayed',
                    'ended',
                    'error',
                  ].contains(state))
                    Text(switch (state) {
                      'starting' => l.sharePending,
                      'waiting' => l.waitingFix,
                      'delayed' => l.delayedLocation,
                      'ended' => l.sharingEnded,
                      _ => l.sharingFailed,
                    }),
                  OutlinedButton.icon(
                    onPressed: shareBusy ? null : sharing,
                    icon: Icon(
                      active ? Icons.stop_circle : Icons.share_location,
                    ),
                    label: Text(active ? l.stopLocation : l.shareLocation),
                  ),
                ],
              ),
            ),
          if (!showMap)
            AutoGrid(
              children: [
                for (final k in entries)
                  KpCard(
                    child: Gapped(
                      children: [
                        Text(k.name(hi), style: context.text.titleLarge),
                        Text(
                          '${k.id} · ${!k.verified
                              ? l.illustrative
                              : k.open
                              ? l.openCentre
                              : l.closedCentre}',
                        ),
                        if (k.landmark(hi).isNotEmpty) Text(k.landmark(hi)),
                        if ((k.data['hours'] ?? '') != '')
                          Text(k.data['hours']),
                        Text(
                          l.pkCount(
                            found.where((f) => f.kendra == k.id).length,
                          ),
                        ),
                        if (origin != null)
                          Text(
                            '${l.airDistance} · ${(const Distance()(origin!, k.point) / 1000).toStringAsFixed(1)} ${l.kmUnit}',
                          ),
                        if (k.verified && k.open)
                          TextButton.icon(
                            onPressed: busy || locating
                                ? null
                                : () => directions(k.id),
                            icon: const Icon(Icons.directions_walk),
                            label: Text(l.walkingDirections),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          if (entries.isNotEmpty && !entries.any((e) => e.verified && e.open))
            Text(l.verifiedOnly),
        ],
      ),
    );
  }
}
