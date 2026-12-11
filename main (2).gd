extends Control

# --- ПЕРЕМЕННЫЕ ИГРЫ ---
var money = 50
var rating = 50
var influence = 30
var stability = 50
var turn = 1

# --- ССЫЛКИ НА УЗЛЫ (Проверьте имена в дереве сцены!) ---
@onready var stats_label = $StatsLabel
@onready var turn_label = $TurnLabel
@onready var event_label = $EventLabel
@onready var choices_box = $ChoicesBox
@onready var background = $Background

# --- БАЗА СОБЫТИЙ (Все ваши события) ---
var events = [
 {
  "id": "start",
  "text": "Вы только что вступили в должность президента. Страна в упадке. С чего начнете?",
  "choices": [
   {"text": "Вложить в экономику", "effects": {"money": -10, "stability": 10}, "next_event": "economy_boost"},
   {"text": "Укрепить армию", "effects": {"money": -15, "influence": 15}, "next_event": "army_boost"}
  ]
 },
 {
  "id": "economy_boost",
  "text": "Экономика пошла в гору! Но местные олигархи недовольны налогами. Что делать?",
  "choices": [
   {"text": "Повысить налоги", "effects": {"money": 20, "rating": -10}},
   {"text": "Оставить всё как есть", "effects": {"money": 0}}
  ]
 },
 {
  "id": "army_boost",
  "text": "Армия довольна. Но на границе соседняя страна начала провокации.",
  "choices": [
   {"text": "Дать отпор", "effects": {"influence": 10, "stability": -5}},
   {"text": "Начать переговоры", "effects": {"rating": 5, "influence": -10}}
  ]
 },
 {
  "id": "dictator_court",
  "text": "Международный суд требует выдать бывшего диктатора, скрывающегося у вас.",
  "choices": [
   {"text": "Выдать диктатора", "effects": {"influence": 15, "rating": -10, "stability": -5}},
   {"text": "Предоставить ему политическое убежище", "effects": {"influence": -20, "rating": 5, "stability": 10}},
   {"text": "Устроить тайную сделку с его счетами в банках", "effects": {"money": 40, "influence": -10, "rating": -15}}
  ]
 },
 {
  "id": "crisis",
  "text": "Глобальный кризис! В стране дефицит бюджета.",
  "choices": [
   {"text": "Урезать соцвыплаты", "effects": {"money": 15, "rating": -15}},
   {"text": "Взять кредит у МВФ", "effects": {"money": 30, "influence": -20}}
  ]
 },
 {
  "id": "scandal",
  "text": "Оппозиция нашла компромат на вашего министра. Что будете делать?",
  "choices": [
   {"text": "Уволить министра", "effects": {"rating": 10, "stability": -5}},
   {"text": "Защитить министра", "effects": {"rating": -10, "stability": 10}}
  ]
 },
 {
  "id": "protest",
  "text": "На улицах начались массовые протесты из-за высоких цен.",
  "choices": [
   {"text": "Разогнать протестующих", "effects": {"rating": -15, "stability": 20, "influence": 5}},
   {"text": "Пойти на уступки", "effects": {"rating": 15, "stability": -10, "money": -10}}
  ]
 },
 {
  "id": "foreign_aid",
  "text": "Крупная держава предлагает вам финансовую помощь в обмен на лояльность.",
  "choices": [
   {"text": "Принять помощь", "effects": {"money": 50, "influence": -20, "rating": -5}},
   {"text": "Отказаться", "effects": {"money": -5, "influence": 10, "rating": 5}}
  ]
 }
]

# --- ЛОГИКА ИГРЫ ---
func _ready():
 trigger_event("start") # Старт игры

# Обновление интерфейса
func update_ui():
 stats_label.text = "💰 Деньги: %d | ⭐ Рейтинг: %d | 📈 Влияние: %d | ⚖️ Стабильность: %d" % [money, rating, influence, stability]
 turn_label.text = "🔄 Ход: %d" % turn

# Запуск конкретного события по ID
func trigger_event(event_id: String):
 # Очистка старых кнопок
 for child in choices_box.get_children():
  child.queue_free()
 
 # Проверка на проигрыш
 if rating <= 0 or stability <= 0:
  end_game()
  return
  
 var ev = null
 # Поиск события по ID
 for e in events:
  if e["id"] == event_id:
   ev = e
   break
   
 # Если ID не найден (защита от ошибок)
 if ev == null:
  ev = events[randi() % events.size()]
  
 event_label.text = "📰 " + ev["text"]
 
 # Создание кнопок
 for choice in ev["choices"]:
  var btn = Button.new()
  var hint = ""
  
  # Показываем эффекты на кнопке
  var eff = choice["effects"]
  if eff.has("money"): hint += " (💰%d)" % eff["money"]
  if eff.has("rating"): hint += " (⭐%d)" % eff["rating"]
  if eff.has("influence"): hint += " (📈%d)" % eff["influence"]
  if eff.has("stability"): hint += " (⚖️%d)" % eff["stability"]
  
  btn.text = choice["text"] + hint
  btn.custom_minimum_size = Vector2(400, 40)
  
  btn.pressed.connect(_on_choice_selected.bind(choice))
  choices_box.add_child(btn)
  
 update_ui()

# Обработка нажатия на кнопку
func _on_choice_selected(choice: Dictionary):
 # Применение эффектов
 var eff = choice["effects"]
 if eff.has("money"): money += eff["money"]
 if eff.has("rating"): rating += eff["rating"]
 if eff.has("influence"): influence += eff["influence"]
 if eff.has("stability"): stability += eff["stability"]
 
 # Ветвление: если есть next_event, запускаем его, иначе - случайное
 if choice.has("next_event"):
  trigger_event(choice["next_event"])
 else:
  turn += 1
  var random_ev = events[randi() % events.size()]
  trigger_event(random_ev["id"])

# Конец игры
func end_game():
 for child in choices_box.get_children():
  child.queue_free()
 event_label.text = "💀 ИГРА ОКОНЧЕНА. Вы потеряли власть."
 stats_label.text = "Итог: вы продержались %d ходов." % turn
 turn_label.text = ""
