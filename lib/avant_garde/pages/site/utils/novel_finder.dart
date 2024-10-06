import 'package:flutter/material.dart';
import 'package:kanji_browser/avant_garde/pages/kanji_broswer.dart';
import 'package:kanji_browser/avant_garde/ui_pieces/texting.dart';
import 'package:kanji_browser/config/config.dart';

class NovelFinder extends StatefulWidget {
  final void Function(
    String? title,
    Map<String, int> tags,
  ) onSearchBook;

  final void Function(String? webSearch) onSearchWeb;

  final String? currentUrl;

  const NovelFinder({
    super.key,
    required this.onSearchBook,
    required this.onSearchWeb,
    this.currentUrl,
  });

  @override
  State<NovelFinder> createState() => _NovelFinderState();
}

class _NovelFinderState extends State<NovelFinder> {
  String? title;
  Map<String, int> tags = {};

  bool searchBook = true;

  late Color activeTab;
  late Color inactiveTab;

  final TextEditingController _controller = TextEditingController();

  void addTag(String s, int i) {
    if (!tags.containsKey(s)) setState(() => tags[s] = i);
  }

  void removeTag(String s, int i) => setState(() => tags.remove(s));

  void setTheme() {
    activeTab = Colors.white;
    inactiveTab = Colors.white30;
    if (KB.of(context).darkMode) {
      activeTab = Colors.black;
      inactiveTab = Colors.black38;
    }
  }

  void _toggleTab() => setState(() => searchBook = !searchBook);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    setTheme();
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: Configuration.MAX_WIDTH),
        child: Column(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TabPill(
                    color: (searchBook) ? activeTab : inactiveTab,
                    text: "Book",
                    onTap: (searchBook) ? null : _toggleTab,
                  ),
                  TabPill(
                    color: (searchBook) ? inactiveTab : activeTab,
                    text: "Web",
                    onTap: (searchBook) ? _toggleTab : null,
                  ),
                ],
              ),
            ),
            SizedBox(height: 15),
            Expanded(
              child: Stack(
                children: [
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24.0),
                        child: Row(
                          children: [
                            Flexible(
                              child: TextField(
                                onChanged: (value) => title = value,
                                onEditingComplete: () =>
                                    widget.onSearchBook(title, tags),
                                decoration: InputDecoration(
                                  contentPadding: EdgeInsets.all(5),
                                  hintText: "Search Book Title (Use Japanese)",
                                  fillColor: Colors.white10,
                                  filled: true,
                                  border: UnderlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                              ),
                            ),

                            // Search
                            SizedBox(width: 10),
                            InkWell(
                              borderRadius: BorderRadius.circular(55),
                              child: Container(
                                padding: EdgeInsets.all(5),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(55),
                                ),
                                child: Icon(
                                  Icons.search,
                                  size: 55,
                                ),
                              ),
                              onTap: () {
                                widget.onSearchBook(title, tags);
                              },
                            )
                          ],
                        ),
                      ),

                      // selected tags
                      Expanded(
                        flex: 2,
                        child: TagsGrid(
                          onClick: removeTag,
                          tags: tags,
                          bordered: false,
                          reversed: true,
                        ),
                      ),
                      SizedBox(height: 10),

                      // all tags
                      SizedBox(height: 10),
                      Expanded(
                        child: AllTagsGrid(onClick: addTag),
                        flex: 5,
                      ),
                    ],
                  ),
                  if (!searchBook)
                    Container(
                      color: Theme.of(context).backgroundColor,
                      width: double.maxFinite,
                      height: double.maxFinite,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24.0),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: TextField(
                                    controller: _controller,
                                    onEditingComplete: () =>
                                        widget.onSearchWeb(_controller.text),
                                    decoration: InputDecoration(
                                      contentPadding: EdgeInsets.all(5),
                                      hintText: "Search / Paste Url",
                                      fillColor: Colors.white10,
                                      filled: true,
                                      border: UnderlineInputBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                    ),
                                  ),
                                ),

                                // Search
                                SizedBox(width: 10),
                                InkWell(
                                  borderRadius: BorderRadius.circular(55),
                                  child: Container(
                                    padding: EdgeInsets.all(5),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(55),
                                    ),
                                    child: Icon(
                                      Icons.search,
                                      size: 55,
                                    ),
                                  ),
                                  onTap: () {
                                    widget.onSearchWeb(_controller.text);
                                  },
                                )
                              ],
                            ),
                            SizedBox(height: 8),
                            if (widget.currentUrl != null)
                              Row(
                                children: [
                                  Flexible(
                                    child: WriteJapanese(
                                      widget.currentUrl ?? "",
                                      wrap: false,
                                    ),
                                  ),
                                  SizedBox(width: 10),
                                  IconButton(
                                    onPressed: () {
                                      _controller.text = widget.currentUrl!;
                                    },
                                    icon: Icon(Icons.edit),
                                  ),
                                ],
                              ),
                          ],
                        ),
                      ),
                    )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class TabPill extends StatelessWidget {
  final Color color;
  final String text;
  final Function? onTap;

  const TabPill({
    Key? key,
    required this.color,
    required this.text,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 80,
      color: color,
      child: Center(
        child: Heading(
          text,
          onTap: onTap,
        ),
      ),
    );
  }
}

class TagsGrid extends StatelessWidget {
  final void Function(String, int) onClick;
  final Map<String, int> tags;
  final bool isFull;
  final bool bordered;
  final bool reversed;
  const TagsGrid({
    super.key,
    required this.onClick,
    required this.tags,
    this.bordered = true,
    this.isFull = false,
    this.reversed = false,
  });

  @override
  Widget build(BuildContext context) {
    final Iterable<String> tagsList;

    if (reversed) {
      tagsList = tags.keys.toList().reversed;
    } else {
      tagsList = tags.keys;
    }
    return Container(
      margin: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        border: (!bordered)
            ? null
            : Border(
                top: BorderSide(),
              ),
      ),
      child: SingleChildScrollView(
        clipBehavior: Clip.hardEdge,
        padding: EdgeInsets.fromLTRB(15, 5, 15, isFull ? 75 : 0),
        child: Wrap(
          alignment: WrapAlignment.center,
          children: tagsList
              .map((e) => InkWell(
                    borderRadius: BorderRadius.circular(29),
                    onTap: () => onClick(e, tags[e]!),
                    child: Container(
                      padding: const EdgeInsets.all(9),
                      margin: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        border: Border.all(color: Color.fromARGB(193, 0, 0, 0)),
                        borderRadius: BorderRadius.circular(29),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          WriteJapanese(
                            e,
                            scale: 1.4,
                          ),
                          if (!isFull) ...[
                            const SizedBox(width: 3),
                            const Icon(
                              Icons.close,
                              size: 16,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ))
              .toList(),
        ),
      ),
    );
  }
}

class AllTagsGrid extends StatelessWidget {
  final void Function(String, int) onClick;
  const AllTagsGrid({super.key, required this.onClick});

  final Map<String, int> allTags = const {
    "isekai": 101,
    "real world": 102,
    "high fantasy": 201,
    "low fantasy": 202,
    "literature": 301,
    "drama": 302,
    "history": 303,
    "mystery": 304,
    "horror": 305,
    "action": 306,
    "comedy": 307,
    "VR game": 401,
    "space": 402,
    "science fiction": 403,
  };

  @override
  Widget build(BuildContext context) {
    return TagsGrid(
      onClick: onClick,
      tags: allTags,
      isFull: true,
    );
  }
}
