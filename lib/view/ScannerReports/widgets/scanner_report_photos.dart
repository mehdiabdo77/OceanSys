part of '../scanner_report_page.dart';

/// فهرست عکس‌های بازدید را از مخزن گزارش می‌گیرد و به‌شکل پیش‌نمایش یا گالری نشان می‌دهد.
class _CustomerPhotos extends StatelessWidget {
  final ScannerReportRepository repository;
  final int code;
  final int? questionnaireId;
  final bool preview;

  const _CustomerPhotos({required this.code, required this.repository, this.questionnaireId, this.preview = false});

  @override
  Widget build(BuildContext context) {
    return _PagedRecords<ScannerReportPhoto>(
      fetch: (beforeId, token) => repository.photos(
        code,
        beforeId: beforeId,
        questionnaireId: questionnaireId,
        preview: preview,
        cancelToken: token,
      ),
      empty: const _ReportEmpty(icon: Icons.photo_outlined, message: 'عکسی برای این بخش ثبت نشده است.'),
      moreLabel: preview ? null : 'عکس‌های بیشتر',
      builder: (context, photos) => preview
          ? SizedBox(
              height: 88,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (index, photo) in photos.take(3).indexed) ...[
                    if (index > 0) const SizedBox(width: 8),
                    Expanded(child: _tile(context, photo)),
                  ],
                ],
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Padding(
                  padding: EdgeInsets.only(bottom: 8),
                  child: Text('برای دیدن عکس‌های دیگر، گالری را به طرفین بکشید. برای زوم، عکس را باز کنید.', overflow: TextOverflow.visible),
                ),
                SizedBox(
                  height: 154 + MediaQuery.textScalerOf(context).scale(60),
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    primary: false,
                    itemCount: photos.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 10),
                    itemBuilder: (context, index) => _tile(context, photos[index]),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _tile(BuildContext context, ScannerReportPhoto photo) {
    return _PhotoTile(
      key: ValueKey(photo.id),
      photo: photo,
      compact: preview,
      loadThumbnail: (token) => repository.photo(code, photo.id, thumbnail: true, cancelToken: token),
      onOpen: () => Navigator.of(context).push<void>(MaterialPageRoute(
        builder: (_) => _ReportPhotoViewer(repository: repository, code: code, photo: photo),
      )),
    );
  }
}

/// کارت عکس شامل تصویر کوچک و، در نمای کامل، اطلاعات ثبت و دکمهٔ باز کردن عکس.
class _PhotoTile extends StatelessWidget {
  final ScannerReportPhoto photo;
  final Future<Uint8List> Function(CancelToken token) loadThumbnail;
  final VoidCallback onOpen;
  final bool compact;

  const _PhotoTile({super.key, required this.photo, required this.loadThumbnail, required this.onOpen, required this.compact});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final date = MaterialLocalizations.of(context).formatCompactDate(photo.visitDate);
    return SizedBox(
      width: compact ? null : 172,
      child: Card.outlined(
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: ColoredBox(
                    color: colors.surfaceContainerHighest,
                    child: _ProtectedReportImage(
                      fetch: loadThumbnail,
                      preview: true,
                      builder: (image) => Image(
                        image: image,
                        fit: BoxFit.cover,
                        excludeFromSemantics: true,
                        errorBuilder: (_, _, _) => const Center(child: Icon(Icons.broken_image_outlined)),
                      ),
                    ),
                  ),
                ),
                if (!compact)
                  Padding(
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(date, style: theme.textTheme.titleSmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                        Text(photo.uploader, maxLines: 1, overflow: TextOverflow.ellipsis),
                      ],
                    ),
                  ),
              ],
            ),
            PositionedDirectional(
              top: 8,
              end: 8,
              child: CircleAvatar(
                radius: 15,
                backgroundColor: colors.surface,
                foregroundColor: colors.onSurface,
                child: const Icon(Icons.zoom_in, size: 19),
              ),
            ),
            Positioned.fill(
              child: Material(
                type: MaterialType.transparency,
                child: Tooltip(
                  message: 'باز کردن عکس بازدید $date',
                  child: InkWell(onTap: onOpen),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// صفحهٔ نمایش عکس اصلی یک بازدید با امکان بزرگ‌نمایی.
class _ReportPhotoViewer extends StatefulWidget {
  final ScannerReportRepository repository;
  final int code;
  final ScannerReportPhoto photo;

  const _ReportPhotoViewer({required this.repository, required this.code, required this.photo});

  @override
  State<_ReportPhotoViewer> createState() => _ReportPhotoViewerState();
}

/// کنترل جابه‌جایی و بزرگ‌نمایی عکس را در صفحهٔ نمایش مدیریت می‌کند.
class _ReportPhotoViewerState extends State<_ReportPhotoViewer> {
  final _transform = TransformationController();
  static const _maxScale = 5.0;

  @override
  void dispose() {
    _transform.dispose();
    super.dispose();
  }

  void _zoom(Size size, double factor) {
    final scale = (_transform.value.getMaxScaleOnAxis() * factor).clamp(1.0, _maxScale).toDouble();
    if (scale == 1) {
      _transform.value = Matrix4.identity();
      return;
    }
    final center = size.center(Offset.zero);
    final scenePoint = _transform.toScene(center);
    final dx = (center.dx - scenePoint.dx * scale).clamp(size.width * (1 - scale), 0.0).toDouble();
    final dy = (center.dy - scenePoint.dy * scale).clamp(size.height * (1 - scale), 0.0).toDouble();
    _transform.value = Matrix4.diagonal3Values(scale, scale, scale)..setTranslationRaw(dx, dy, 0);
  }

  @override
  Widget build(BuildContext context) {
    final photo = widget.photo;
    final date = MaterialLocalizations.of(context).formatCompactDate(photo.visitDate);
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('عکس بازدید')),
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _ProtectedReportImage(
                  fetch: (token) => widget.repository.photo(widget.code, photo.id, cancelToken: token),
                  builder: (image) => Column(
                    children: [
                      Expanded(
                        child: LayoutBuilder(builder: (context, constraints) {
                          final size = constraints.biggest;
                          final colors = Theme.of(context).colorScheme;
                          return Stack(
                            fit: StackFit.expand,
                            children: [
                              ColoredBox(
                                color: colors.surfaceContainerLow,
                                child: InteractiveViewer(
                                  transformationController: _transform,
                                  maxScale: _maxScale,
                                  child: SizedBox.expand(
                                    child: Image(
                                      image: image,
                                      fit: BoxFit.contain,
                                      semanticLabel: 'عکس بازدید $date',
                                      errorBuilder: (_, _, _) => const Center(child: Text('نمایش عکس ممکن نیست.')),
                                    ),
                                  ),
                                ),
                              ),
                              PositionedDirectional(
                                top: 8,
                                end: 8,
                                child: Material(
                                  color: colors.surface,
                                  borderRadius: BorderRadius.circular(20),
                                  elevation: 2,
                                  child: Column(
                                    children: [
                                      IconButton(tooltip: 'بزرگ‌نمایی', icon: const Icon(Icons.zoom_in), onPressed: () => _zoom(size, 1.4)),
                                      IconButton(tooltip: 'کوچک‌نمایی', icon: const Icon(Icons.zoom_out), onPressed: () => _zoom(size, 1 / 1.4)),
                                      IconButton(tooltip: 'اندازهٔ اولیه', icon: const Icon(Icons.fit_screen), onPressed: () => _transform.value = Matrix4.identity()),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          );
                        }),
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                        child: Text('با دو انگشت زوم کنید یا از دکمه‌ها استفاده کنید.', textAlign: TextAlign.center, overflow: TextOverflow.visible),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    _ReportTag(date),
                    _ReportTag('مسیر ${photo.route}'),
                    _ReportTag(photo.uploader),
                    if (photo.questionnaireId case final id?) _ReportTag('پرسش‌نامه $id'),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// تصویری که داده‌اش از یک درخواست احراز هویت‌شده بارگیری می‌شود.
class _ProtectedReportImage extends StatefulWidget {
  final Future<Uint8List> Function(CancelToken token) fetch;
  final Widget Function(MemoryImage image) builder;
  final bool preview;

  const _ProtectedReportImage({required this.fetch, required this.builder, this.preview = false});

  @override
  State<_ProtectedReportImage> createState() => _ProtectedReportImageState();
}

/// دریافت، لغو و تلاش مجدد برای بارگیری تصویر و وضعیت نمایش آن را مدیریت می‌کند.
class _ProtectedReportImageState extends State<_ProtectedReportImage> {
  CancelToken? _request;
  MemoryImage? _image;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  /// بایت‌های تصویر را می‌گیرد و نتیجهٔ درخواست لغوشده یا ویجت بسته‌شده را نادیده می‌گیرد.
  Future<void> _load() async {
    _request?.cancel();
    final request = _request = CancelToken();
    setState(() => _error = null);
    try {
      final bytes = await widget.fetch(request);
      if (mounted && !request.isCancelled) setState(() => _image = MemoryImage(bytes));
    } catch (error) {
      if (mounted && !request.isCancelled) setState(() => _error = error);
    }
  }

  @override
  void dispose() {
    _request?.cancel();
    _image?.evict();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_error case final error?) {
      return widget.preview
          ? const Center(child: Icon(Icons.broken_image_outlined, semanticLabel: 'پیش‌نمایش در دسترس نیست'))
          : Center(child: _ReportError(error: error, onRetry: _load));
    }
    if (_image case final image?) return widget.builder(image);
    return const Center(child: SizedBox.square(dimension: 22, child: CircularProgressIndicator(strokeWidth: 2)));
  }
}
