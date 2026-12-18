import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = NovaStore();
  await store.load();
  runApp(NovaApp(store: store));
}

class NovaTask {
  NovaTask(
    this.id,
    this.title, {
    this.notes = '',
    this.priority = 'Medium',
    this.category = 'Personal',
    this.due,
    this.minutes,
    this.done = false,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  final String id;
  final String title;
  final String notes;
  final String priority;
  final String category;
  final DateTime? due;
  final int? minutes;
  final bool done;
  final DateTime createdAt;

  NovaTask copy({bool? done}) => NovaTask(
        id,
        title,
        notes: notes,
        priority: priority,
        category: category,
        due: due,
        minutes: minutes,
        done: done ?? this.done,
        createdAt: createdAt,
      );

  Map<String, dynamic> json() => {
        'id': id,
        'title': title,
        'notes': notes,
        'priority': priority,
        'category': category,
        'due': due?.toIso8601String(),
        'minutes': minutes,
        'done': done,
        'createdAt': createdAt.toIso8601String(),
      };

  factory NovaTask.read(Map<String, dynamic> json) => NovaTask(
        json['id'] as String,
        json['title'] as String,
        notes: json['notes'] as String? ?? '',
        priority: json['priority'] as String? ?? 'Medium',
        category: json['category'] as String? ?? 'Personal',
        due: json['due'] == null
            ? null
            : DateTime.parse(json['due'] as String),
        minutes: json['minutes'] as int?,
        done: json['done'] as bool? ?? false,
        createdAt: json['createdAt'] == null
            ? DateTime.now()
            : DateTime.parse(json['createdAt'] as String),
      );
}
class NovaEvent {
  NovaEvent(this.title,this.detail,this.at);
  final String title,detail; final DateTime at;
  Map<String,dynamic> json()=>{'title':title,'detail':detail,'at':at.toIso8601String()};
  factory NovaEvent.read(Map<String,dynamic> j)=>NovaEvent(j['title'],j['detail'],DateTime.parse(j['at']));
}
class NovaStore extends ChangeNotifier {
  static const key='nova.workspace.v1';
  final tasks=<NovaTask>[]; final events=<NovaEvent>[]; final week=List<int>.filled(7,0);
  String name='there',style='Deep work'; ThemeMode theme=ThemeMode.dark;
  bool onboarding=false,haptics=true,notifications=false; int sessions=0;
  Future<void> load() async {
    final p=await SharedPreferences.getInstance(); final raw=p.getString(key); if(raw==null)return;
    try {final j=jsonDecode(raw) as Map<String,dynamic>;
      tasks.addAll((j['tasks'] as List? ?? []).map((e)=>NovaTask.read(Map<String,dynamic>.from(e))));
      events.addAll((j['events'] as List? ?? []).map((e)=>NovaEvent.read(Map<String,dynamic>.from(e))));
      name=j['name']??name; style=j['style']??style; onboarding=j['onboarding']??false;
      haptics=j['haptics']??true; notifications=j['notifications']??false; sessions=j['sessions']??0;
      theme=ThemeMode.values.firstWhere((e)=>e.name==(j['theme']??'dark'),orElse:()=>ThemeMode.dark);
      final w=(j['week'] as List? ?? []).cast<int>(); for(var i=0;i<w.length&&i<7;i++){week[i]=w[i];}
    } catch (_) {}
  }
  Future<void> save() async {
    final p=await SharedPreferences.getInstance();
    await p.setString(key,jsonEncode({'tasks':tasks.map((e)=>e.json()).toList(),'events':events.map((e)=>e.json()).toList(),'name':name,'style':style,'onboarding':onboarding,'haptics':haptics,'notifications':notifications,'sessions':sessions,'theme':theme.name,'week':week}));
    notifyListeners();
  }
  void log(String title,String detail)=>events.insert(0,NovaEvent(title,detail,DateTime.now()));
  Future<void> add(NovaTask t) async {tasks.insert(0,t);log('Task created',t.title);await save();}
  Future<void> toggle(NovaTask t) async {final i=tasks.indexWhere((e)=>e.id==t.id);if(i<0)return;tasks[i]=t.copy(done:!t.done);log(tasks[i].done?'Task completed':'Task reopened',t.title);await save();}
  Future<void> edit(NovaTask t) async {final i=tasks.indexWhere((e)=>e.id==t.id);if(i>=0){tasks[i]=t;log('Task updated',t.title);await save();}}
  Future<void> remove(NovaTask t) async {tasks.removeWhere((e)=>e.id==t.id);log('Task deleted',t.title);await save();}
  Future<void> undo(NovaTask t) async {tasks.insert(0,t);await save();}
  Future<void> focus(int minutes,String label) async {if(minutes<1)return;sessions++;week[DateTime.now().weekday-1]+=minutes;log('Focus session','$label · $minutes min');await save();}
  Future<void> reset() async {tasks.clear();events.clear();sessions=0;week.fillRange(0,7,0);await save();}
  Map<String,dynamic> export()=>{'tasks':tasks.map((e)=>e.json()).toList(),'events':events.map((e)=>e.json()).toList(),'name':name,'sessions':sessions,'week':week};
}
class NovaApp extends StatelessWidget {
  const NovaApp({super.key,required this.store}); final NovaStore store;
  @override Widget build(BuildContext context)=>AnimatedBuilder(animation:store,builder:(_,__)=>MaterialApp(
    debugShowCheckedModeBanner:false,title:'Nova',themeMode:store.theme,theme:makeTheme(Brightness.light),darkTheme:makeTheme(Brightness.dark),
    home:store.onboarding?NovaShell(store:store):Welcome(store:store)));
}
ThemeData makeTheme(Brightness b) {
  final dark=b==Brightness.dark; final base=ThemeData(useMaterial3:true,brightness:b,colorScheme:ColorScheme.fromSeed(seedColor:const Color(0xFF9275FF),brightness:b));
  return base.copyWith(scaffoldBackgroundColor:dark?const Color(0xFF090A10):const Color(0xFFF5F5FA),
    textTheme:GoogleFonts.interTextTheme(base.textTheme),
    cardTheme:CardThemeData(color:dark?const Color(0xFF151722):Colors.white,elevation:0,margin:EdgeInsets.zero,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(20))),
    snackBarTheme:const SnackBarThemeData(behavior:SnackBarBehavior.floating));
}
class Welcome extends StatefulWidget {const Welcome({super.key,required this.store});final NovaStore store;@override State<Welcome> createState()=>_WelcomeState();}
class _WelcomeState extends State<Welcome>{
 final c=TextEditingController();
 @override Widget build(BuildContext context)=>Scaffold(body:SafeArea(child:Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:500),child:Padding(padding:const EdgeInsets.all(28),child:Column(mainAxisAlignment:MainAxisAlignment.center,crossAxisAlignment:CrossAxisAlignment.start,children:[
  Icon(Icons.auto_awesome_rounded,size:42,color:Theme.of(context).colorScheme.primary),const SizedBox(height:28),
  const Text('Make room for what matters.',style:TextStyle(fontSize:34,fontWeight:FontWeight.w800,height:1.12)),
  const SizedBox(height:12),const Text('A quieter space for focused work, thoughtful planning and steady progress.',style:TextStyle(fontSize:16,height:1.5)),
  const SizedBox(height:28),TextField(controller:c,decoration:const InputDecoration(labelText:'Your name',border:OutlineInputBorder())),
  const Spacer(),SizedBox(width:double.infinity,child:FilledButton(onPressed:()async{widget.store.name=c.text.trim().isEmpty?'there':c.text.trim();widget.store.onboarding=true;widget.store.log('Workspace created','Welcome to Nova');await widget.store.save();if(context.mounted)Navigator.pushReplacement(context,MaterialPageRoute(builder:(_)=>NovaShell(store:widget.store)));},child:const Padding(padding:EdgeInsets.all(14),child:Text('Create my workspace'))))
 ]))))));
}
class NovaShell extends StatefulWidget {const NovaShell({super.key,required this.store});final NovaStore store;@override State<NovaShell> createState()=>_NovaShellState();}
class _NovaShellState extends State<NovaShell>{
 int tab=0; final labels=['Home','Tasks','Focus','Activity','Insights','Profile','Settings'];
 final icons=[Icons.grid_view_rounded,Icons.checklist_rounded,Icons.timer_outlined,Icons.bolt_rounded,Icons.insights_rounded,Icons.person_outline_rounded,Icons.tune_rounded];
 @override Widget build(BuildContext context){
  final wide=MediaQuery.sizeOf(context).width>=760;
  final pages=[Home(store:widget.store,go:(v)=>setState(()=>tab=v)),Tasks(store:widget.store),Focus(store:widget.store),Activity(store:widget.store),Insights(store:widget.store),Profile(store:widget.store),Settings(store:widget.store)];
  return Scaffold(body:SafeArea(child:Row(children:[
   if(wide)NavigationRail(extended:MediaQuery.sizeOf(context).width>1050,selectedIndex:tab,onDestinationSelected:(v)=>setState(()=>tab=v),leading:Padding(padding:const EdgeInsets.all(20),child:Icon(Icons.auto_awesome,color:Theme.of(context).colorScheme.primary,size:28)),destinations:[for(var i=0;i<labels.length;i++)NavigationRailDestination(icon:Icon(icons[i]),label:Text(labels[i]))]),
   Expanded(child:Column(children:[Padding(padding:const EdgeInsets.fromLTRB(22,16,22,8),child:Row(children:[Expanded(child:Text(labels[tab],style:const TextStyle(fontSize:22,fontWeight:FontWeight.w800))),IconButton(tooltip:'Theme',onPressed:(){widget.store.theme=widget.store.theme==ThemeMode.dark?ThemeMode.light:ThemeMode.dark;widget.store.save();},icon:const Icon(Icons.brightness_6_outlined))])),Expanded(child:IndexedStack(index:tab,children:pages))]))
  ])),bottomNavigationBar:wide?null:NavigationBar(selectedIndex:tab,onDestinationSelected:(v)=>setState(()=>tab=v),destinations:[for(var i=0;i<labels.length;i++)NavigationDestination(icon:Icon(icons[i]),label:labels[i])]));
 }
}
class Home extends StatelessWidget {
 const Home({super.key,required this.store,required this.go});final NovaStore store;final ValueChanged<int> go;
 @override Widget build(BuildContext context){
  final h=DateTime.now().hour;final greeting=h<12?'Good morning':h<17?'Good afternoon':'Good evening';
  final today = store.tasks.where((task) => _same(task.due ?? task.createdAt, DateTime.now())).toList();
  final done=today.where((t)=>t.done).length;final next=store.tasks.where((t)=>!t.done).take(4).toList();
  return ListView(padding:const EdgeInsets.all(22),children:[
   Text('$greeting, ${store.name}',style:TextStyle(color:Theme.of(context).colorScheme.onSurfaceVariant)),
   const SizedBox(height:5),const Text('Make today count.',style:TextStyle(fontSize:30,fontWeight:FontWeight.w800)),
   const SizedBox(height:20),Container(padding:const EdgeInsets.all(22),decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFF7055D9),Color(0xFF453B91)]),borderRadius:BorderRadius.circular(24)),child:Row(children:[
    SizedBox(width:76,height:76,child:Stack(fit:StackFit.expand,children:[CircularProgressIndicator(value:today.isEmpty?0:done/today.length,color:Colors.white,backgroundColor:Colors.white24,strokeWidth:7),Center(child:Text('$done/${today.length}',style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w800)))])),
    const SizedBox(width:18),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('YOUR DAILY MOMENTUM',style:TextStyle(color:Colors.white70,fontSize:11,letterSpacing:1.2)),const SizedBox(height:8),Text(today.isEmpty?'Start with one small task.':'${today.length - done} tasks left today.',style:const TextStyle(color:Colors.white,fontSize:17,fontWeight:FontWeight.w700))]))
   ])),
   const SizedBox(height:14),Row(children:[Expanded(child:Metric('Focus sessions','${store.sessions}',Icons.timer_outlined)),const SizedBox(width:10),Expanded(child:Metric('Focus this week','${store.week.reduce((a,b)=>a+b)}m',Icons.bolt_rounded))]),
   const SizedBox(height:24),const Heading('Quick actions'),const SizedBox(height:10),Wrap(spacing:8,children:[
    ActionChip(avatar:const Icon(Icons.add),label:const Text('Add task'),onPressed:()=>taskSheet(context,store)),
    ActionChip(avatar:const Icon(Icons.play_arrow),label:const Text('Start focus'),onPressed:()=>go(2)),
    ActionChip(avatar:const Icon(Icons.insights),label:const Text('Insights'),onPressed:()=>go(4))]),
   const SizedBox(height:24),Heading('Up next',action:'All tasks',onTap:()=>go(1)),const SizedBox(height:8),
   if(next.isEmpty)const Empty(icon:Icons.check_circle_outline,title:'Clear space, clear mind',text:'You are all caught up. Add a task when you are ready.')
   else ...next.map((t)=>TaskRow(task:t,store:store))
  ]);
 }
}
class Tasks extends StatefulWidget {const Tasks({super.key,required this.store});final NovaStore store;@override State<Tasks> createState()=>_TasksState();}
class _TasksState extends State<Tasks>{String filter='All',search='';
 @override Widget build(BuildContext context){
  final now=DateTime.now();final list=storeList(widget.store,filter,search,now);
  return Column(children:[
   Padding(padding:const EdgeInsets.fromLTRB(20,6,20,10),child:TextField(onChanged:(v)=>setState(()=>search=v),decoration:const InputDecoration(prefixIcon:Icon(Icons.search),hintText:'Search tasks',border:OutlineInputBorder()))),
   SingleChildScrollView(scrollDirection:Axis.horizontal,padding:const EdgeInsets.symmetric(horizontal:18),child:Row(children:[for(final f in ['All','Today','Upcoming','Completed'])Padding(padding:const EdgeInsets.only(right:8),child:ChoiceChip(label:Text(f),selected:filter==f,onSelected:(_)=>setState(()=>filter=f)))])),
   Expanded(child:list.isEmpty?Empty(icon:Icons.inbox_outlined,title:'Nothing on this list',text:'Create a task or try another filter.',action:'Add task',tap:()=>taskSheet(context,widget.store)):ListView.separated(padding:const EdgeInsets.all(20),itemCount:list.length,separatorBuilder:(_,__)=>const SizedBox(height:8),itemBuilder:(_,i)=>TaskRow(task:list[i],store:widget.store,editable:true)))
  ]);
 }
}
List<NovaTask> storeList(NovaStore s,String f,String q,DateTime n)=>s.tasks.where((t){
 final match=t.title.toLowerCase().contains(q.toLowerCase())||t.category.toLowerCase().contains(q.toLowerCase());
 final filter=f=='All'||(f=='Completed'&&t.done)||(f=='Today'&&_same(t.due??t.createdAt,n))||(f=='Upcoming'&&!t.done&&t.due!=null&&t.due!.isAfter(DateTime(n.year,n.month,n.day)));
 return match&&filter;
}).toList();
class TaskRow extends StatelessWidget {const TaskRow({super.key,required this.task,required this.store,this.editable=false});final NovaTask task;final NovaStore store;final bool editable;
 @override Widget build(BuildContext context)=>Card(child:Row(children:[
  Checkbox(value:task.done,onChanged:(_)=>store.toggle(task)),
  Expanded(child:InkWell(onTap:editable?()=>taskSheet(context,store,task):null,child:Padding(padding:const EdgeInsets.symmetric(vertical:14),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
   Text(task.title,style:TextStyle(fontWeight:FontWeight.w700,decoration:task.done?TextDecoration.lineThrough:null)),
   const SizedBox(height:4),Text(task.notes.isEmpty ? '${task.category} · ${task.priority}${task.minutes == null ? '' : ' · ${task.minutes} min'}' : task.notes, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant))
  ])))),
  if(editable)PopupMenuButton<String>(onSelected:(v)async{if(v=='edit')taskSheet(context,store,task);if(v=='delete'){await store.remove(task);if(context.mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:const Text('Task deleted'),action:SnackBarAction(label:'Undo',onPressed:()=>store.undo(task))));}},itemBuilder:(_)=>const [PopupMenuItem(value:'edit',child:Text('Edit')),PopupMenuItem(value:'delete',child:Text('Delete'))])
 ]));
}
Future<void> taskSheet(BuildContext context,NovaStore store,[NovaTask? old]) async {
 final title=TextEditingController(text:old?.title??'');final notes=TextEditingController(text:old?.notes??'');final mins=TextEditingController(text:old?.minutes?.toString()??'');
 String priority=old?.priority??'Medium',category=old?.category??'Personal';DateTime? due=old?.due;
 await showModalBottomSheet<void>(context:context,isScrollControlled:true,showDragHandle:true,builder:(ctx)=>StatefulBuilder(builder:(ctx,set)=>Padding(padding:EdgeInsets.fromLTRB(20,8,20,MediaQuery.viewInsetsOf(ctx).bottom+20),child:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.start,children:[
  Text(old==null?'Create task':'Edit task',style:const TextStyle(fontSize:22,fontWeight:FontWeight.w800)),const SizedBox(height:14),
  TextField(controller:title,decoration:const InputDecoration(labelText:'Title',border:OutlineInputBorder())),const SizedBox(height:10),
  TextField(controller:notes,maxLines:2,decoration:const InputDecoration(labelText:'Notes',border:OutlineInputBorder())),const SizedBox(height:10),
  DropdownButtonFormField<String>(value:priority,decoration:const InputDecoration(labelText:'Priority'),items:['Low','Medium','High'].map((e)=>DropdownMenuItem(value:e,child:Text(e))).toList(),onChanged:(v)=>set(()=>priority=v??priority)),
  const SizedBox(height:8),DropdownButtonFormField<String>(value:category,decoration:const InputDecoration(labelText:'Category'),items:['Personal','Work','Study','Health','Other'].map((e)=>DropdownMenuItem(value:e,child:Text(e))).toList(),onChanged:(v)=>set(()=>category=v??category)),
  TextField(controller:mins,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'Estimated minutes')),
  Row(children:[Text(due==null?'No due date':'Due ${due!.toLocal().toString().split(' ').first}'),const Spacer(),TextButton(onPressed:()async{final d=await showDatePicker(context:ctx,firstDate:DateTime.now().subtract(const Duration(days:365)),lastDate:DateTime.now().add(const Duration(days:3650)),initialDate:due??DateTime.now());if(d!=null)set(()=>due=d);},child:const Text('Set date')),if(due!=null)IconButton(onPressed:()=>set(()=>due=null),icon:const Icon(Icons.close))]),
  const SizedBox(height:10),SizedBox(width:double.infinity,child:FilledButton(onPressed:()async{if(title.text.trim().isEmpty)return;final t=NovaTask(old?.id??DateTime.now().microsecondsSinceEpoch.toString(),title.text.trim(),notes:notes.text.trim(),priority:priority,category:category,due:due,minutes:int.tryParse(mins.text),done:old?.done??false);if(old==null){await store.add(t);}else{await store.edit(t);}if(ctx.mounted)Navigator.pop(ctx);},child:Text(old==null?'Create task':'Save changes')))
 ])))));
}
class Focus extends StatefulWidget {const Focus({super.key,required this.store});final NovaStore store;@override State<Focus> createState()=>_FocusState();}
class _FocusState extends State<Focus>{Timer? timer;int total=1500,left=1500;bool running=false;String label='Free focus';
 String get clock=>'${(left ~/ 60).toString().padLeft(2, '0')}:${(left % 60).toString().padLeft(2, '0')}';
 void start(){timer?.cancel();setState(()=>running=true);timer=Timer.periodic(const Duration(seconds:1),(t){if(!mounted)return;if(left<=1){t.cancel();setState(()=>left=0);finish();}else{setState(()=>left--);}});}
 Future<void> finish()async{timer?.cancel();setState(()=>running=false);await widget.store.focus((total-left)~/60,label);if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Focus session saved')));}
 @override void dispose(){timer?.cancel();super.dispose();}
 @override Widget build(BuildContext context)=>ListView(padding:const EdgeInsets.all(24),children:[
  const Text('Protect your attention.',style:TextStyle(fontSize:26,fontWeight:FontWeight.w800)),const SizedBox(height:28),
  Center(child:SizedBox(width:230,height:230,child:Stack(fit:StackFit.expand,children:[CircularProgressIndicator(value:total==0?0:left/total,strokeWidth:9),Center(child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[Text(clock,style:const TextStyle(fontSize:48,fontWeight:FontWeight.w800)),Text(label)]) )]))),
  const SizedBox(height:24),Wrap(alignment:WrapAlignment.center,spacing:8,children:[for(final m in [25,5,50])ChoiceChip(label:Text('$m min'),selected:total==m*60,onSelected:running?null:(_)=>setState(()=>total=left=m*60))]),
  const SizedBox(height:16),
  DropdownButtonFormField<String>(
    value: ['Free focus', ...widget.store.tasks.where((task) => !task.done).map((task) => task.title).toSet()].contains(label) ? label : 'Free focus',
    decoration: const InputDecoration(labelText: 'Choose a task or free focus'),
    items: ['Free focus', ...widget.store.tasks.where((task) => !task.done).map((task) => task.title).toSet()]
        .map((title) => DropdownMenuItem(value: title, child: Text(title, overflow: TextOverflow.ellipsis)))
        .toList(),
    onChanged: running ? null : (value) => setState(() => label = value ?? 'Free focus'),
  ),
  const SizedBox(height:12),
  TextField(enabled:!running,decoration:const InputDecoration(labelText:'Focus label (optional)',border:OutlineInputBorder()),onChanged:(v){if(v.trim().isNotEmpty)setState(()=>label=v.trim());}),
  const SizedBox(height:16),Row(children:[Expanded(child:FilledButton(onPressed:running?(){timer?.cancel();setState(()=>running=false);}:start,child:Text(running?'Pause':'Start'))),const SizedBox(width:8),Expanded(child:OutlinedButton(onPressed:()=>setState((){timer?.cancel();running=false;left=total;}),child:const Text('Reset'))),IconButton(onPressed:left==total?null:finish,icon:const Icon(Icons.stop_circle_outlined))]),
  const SizedBox(height:12),Text('The timer continues while you move between tabs.',textAlign:TextAlign.center,style:TextStyle(color:Theme.of(context).colorScheme.onSurfaceVariant))
 ]);
}
class Activity extends StatelessWidget {const Activity({super.key,required this.store});final NovaStore store;
 @override Widget build(BuildContext context){final groups=<String,List<NovaEvent>>{};for(final e in store.events){groups.putIfAbsent(_day(e.at),()=>[]).add(e);}
 return ListView(padding:const EdgeInsets.all(22),children:[const Text('Your recent momentum',style:TextStyle(fontSize:25,fontWeight:FontWeight.w800)),const SizedBox(height:16),
 Row(children:[Expanded(child:Metric('Tasks done',store.tasks.where((e)=>e.done).length.toString(),Icons.task_alt)),const SizedBox(width:8),Expanded(child:Metric('Focus sessions','${store.sessions}',Icons.timer))]),const SizedBox(height:20),
 if(groups.isEmpty)const Empty(icon:Icons.history,title:'Your story starts here',text:'Task and focus activity will appear here.')
 else for(final g in groups.entries)...[Heading(g.key),const SizedBox(height:8),Card(child:Column(children:[for(final e in g.value)ListTile(leading:const Icon(Icons.circle,size:10),title:Text(e.title),subtitle:Text(e.detail),trailing:Text('${e.at.hour.toString().padLeft(2, '0')}:${e.at.minute.toString().padLeft(2, '0')}'))])),const SizedBox(height:14)]
 ]);}
}
class Insights extends StatelessWidget {const Insights({super.key,required this.store});final NovaStore store;
 @override Widget build(BuildContext context){final total=store.tasks.length;final done=store.tasks.where((e)=>e.done).length;final max=store.week.fold<int>(1,(a,b)=>a>b?a:b);
 return ListView(padding:const EdgeInsets.all(22),children:[const Text('Progress, not perfection.',style:TextStyle(fontSize:25,fontWeight:FontWeight.w800)),const SizedBox(height:18),
 Row(children:[Expanded(child:Metric('Completion',total==0?'0%':'${(done * 100 / total).round()}%',Icons.task_alt)),const SizedBox(width:8),Expanded(child:Metric('Sessions','${store.sessions}',Icons.bolt))]),
 const SizedBox(height:24),const Heading('Focus this week'),const SizedBox(height:12),Card(child:Padding(padding:const EdgeInsets.all(16),child:SizedBox(height:170,child:Row(crossAxisAlignment:CrossAxisAlignment.end,children:[for(var i=0;i<7;i++)Expanded(child:Column(mainAxisAlignment:MainAxisAlignment.end,children:[Text('${store.week[i]}m',style:const TextStyle(fontSize:10)),const SizedBox(height:6),Container(height:100*store.week[i]/max+3,margin:const EdgeInsets.symmetric(horizontal:5),decoration:BoxDecoration(color:Theme.of(context).colorScheme.primary,borderRadius:BorderRadius.circular(8))),const SizedBox(height:7),Text(['M','T','W','T','F','S','S'][i])]))])))),
 const SizedBox(height:20),const Heading('A useful next step'),const SizedBox(height:8),Card(child:Padding(padding:const EdgeInsets.all(18),child:Text(total==0?'Start with one clear task. A small commitment is easier to keep than a perfect plan.':done/total<.5?'Choose three priorities for tomorrow. A shorter list makes finishing more achievable.':'You are building consistency. Protect one uninterrupted focus block tomorrow.',style:const TextStyle(height:1.5))))
 ]);}
}
class Profile extends StatelessWidget {const Profile({super.key,required this.store});final NovaStore store;
 @override Widget build(BuildContext context)=>ListView(padding:const EdgeInsets.all(22),children:[Center(child:CircleAvatar(radius:40,child:Text(store.name[0].toUpperCase(),style:const TextStyle(fontSize:28)))),const SizedBox(height:12),Center(child:Text(store.name,style:const TextStyle(fontSize:24,fontWeight:FontWeight.w800))),
  TextButton.icon(
    onPressed: () {
      var updatedName = store.name;
      showDialog<void>(
        context: context,
        builder: (dialogContext) => StatefulBuilder(
          builder: (dialogContext, refresh) => AlertDialog(
            title: const Text('Your display name'),
            content: TextField(
              autofocus: true,
              controller: TextEditingController(text: updatedName),
              onChanged: (value) => updatedName = value,
              decoration: const InputDecoration(hintText: 'Enter your name'),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancel')),
              FilledButton(
                onPressed: () async {
                  if (updatedName.trim().isNotEmpty) {
                    store.name = updatedName.trim();
                    await store.save();
                  }
                  if (dialogContext.mounted) Navigator.pop(dialogContext);
                },
                child: const Text('Save'),
              ),
            ],
          ),
        ),
      );
    },
    icon: const Icon(Icons.edit_outlined, size: 16),
    label: const Text('Edit name'),
  ),
  const SizedBox(height:22),const Heading('Your progress'),const SizedBox(height:8),
 Row(children:[Expanded(child:Metric('Tasks done',store.tasks.where((e)=>e.done).length.toString(),Icons.task_alt)),const SizedBox(width:8),Expanded(child:Metric('Focus sessions','${store.sessions}',Icons.timer))]),const SizedBox(height:20),Card(child:Padding(padding:const EdgeInsets.all(16),child:DropdownButtonFormField<String>(value:store.style,decoration:const InputDecoration(labelText:'Work style'),items:['Deep work','Balanced','Flexible'].map((e)=>DropdownMenuItem(value:e,child:Text(e))).toList(),onChanged:(v){if(v!=null){store.style=v;store.save();}}))),const SizedBox(height:20),const Card(child:Padding(padding:EdgeInsets.all(18),child:Text('Nova is a local-first productivity space. Your tasks and preferences stay on this device. No account required.',style:TextStyle(height:1.5))))]);
}
class Settings extends StatelessWidget {const Settings({super.key,required this.store});final NovaStore store;
 @override Widget build(BuildContext context)=>ListView(padding:const EdgeInsets.all(22),children:[const Text('Make Nova yours.',style:TextStyle(fontSize:25,fontWeight:FontWeight.w800)),const SizedBox(height:16),
 Card(child:Padding(padding:const EdgeInsets.all(16),child:DropdownButtonFormField<ThemeMode>(value:store.theme,decoration:const InputDecoration(labelText:'Appearance'),items:const [DropdownMenuItem(value:ThemeMode.system,child:Text('System')),DropdownMenuItem(value:ThemeMode.light,child:Text('Light')),DropdownMenuItem(value:ThemeMode.dark,child:Text('Dark'))],onChanged:(v){if(v!=null){store.theme=v;store.save();}}))),
 const SizedBox(height:14),Card(child:Column(children:[SwitchListTile(title:const Text('Haptics'),value:store.haptics,onChanged:(v){store.haptics=v;store.save();}),const Divider(height:1),SwitchListTile(title:const Text('Notifications'),subtitle:const Text('Preference only; scheduling not enabled'),value:store.notifications,onChanged:(v){store.notifications=v;store.save();})])),
 const SizedBox(height:14),Card(child:Column(children:[ListTile(leading:const Icon(Icons.ios_share),title:const Text('Export local data'),subtitle:const Text('Copy JSON backup to clipboard'),onTap:()async{await Clipboard.setData(ClipboardData(text:const JsonEncoder.withIndent('  ').convert(store.export())));if(context.mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Backup copied')));}),
 const Divider(height:1),ListTile(leading:const Icon(Icons.delete_outline),title:const Text('Reset local data'),onTap:()async{final ok=await showDialog<bool>(context:context,builder:(c)=>AlertDialog(title:const Text('Reset Nova?'),content:const Text('This permanently clears tasks and activity.'),actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('Cancel')),FilledButton(onPressed:()=>Navigator.pop(c,true),child:const Text('Reset'))]));if(ok==true)await store.reset();})])),
 const SizedBox(height:16),const Center(child:Text('Nova · Version 1.1.0',style:TextStyle(color:Colors.grey))),const Center(child:Text('Local-first. No account. No remote sync.',style:TextStyle(color:Colors.grey)))]);
}
class Metric extends StatelessWidget {const Metric(this.label,this.value,this.icon,{super.key});final String label,value;final IconData icon;
 @override Widget build(BuildContext context)=>Card(child:Padding(padding:const EdgeInsets.all(14),child:Row(children:[Icon(icon,color:Theme.of(context).colorScheme.primary),const SizedBox(width:10),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(value,style:const TextStyle(fontSize:20,fontWeight:FontWeight.w800)),Text(label,style:const TextStyle(fontSize:12))]))])));
}
class Heading extends StatelessWidget {const Heading(this.title,{super.key,this.action,this.onTap});final String title;final String? action;final VoidCallback? onTap;
 @override Widget build(BuildContext context)=>Row(children:[Expanded(child:Text(title,style:const TextStyle(fontSize:18,fontWeight:FontWeight.w800))),if(action!=null)TextButton(onPressed:onTap,child:Text(action!))]);
}
class Empty extends StatelessWidget {const Empty({super.key,required this.icon,required this.title,required this.text,this.action,this.tap});final IconData icon;final String title,text;final String? action;final VoidCallback? tap;
 @override Widget build(BuildContext context)=>Center(child:Padding(padding:const EdgeInsets.all(28),child:Column(mainAxisSize:MainAxisSize.min,children:[Icon(icon,size:42,color:Theme.of(context).colorScheme.primary),const SizedBox(height:12),Text(title,style:const TextStyle(fontSize:19,fontWeight:FontWeight.w800)),const SizedBox(height:6),Text(text,textAlign:TextAlign.center,style:const TextStyle(height:1.4)),if(action!=null)TextButton(onPressed:tap,child:Text(action!))])));
}
bool _same(DateTime a,DateTime b)=>a.year==b.year&&a.month==b.month&&a.day==b.day;
String _day(DateTime d){final n=DateTime.now();if(_same(d,n))return 'Today';if(_same(d,n.subtract(const Duration(days:1))))return 'Yesterday';return '${d.day}/${d.month}/${d.year}';}
