/// The approved Play Store copy: pt-BR from spec 009 › Store listing copy,
/// en-US from plan 009 › Store listing copy. Section titles use Play's
/// `<b>` markup. Change it only with the spec.
const Map<String, ({String title, String short, String full})> approvedCopy = {
  'pt-BR': (
    title: 'Habloom: hábitos diários',
    short:
        'Cresça 1% a cada dia: hábitos, sequências e um jardim que floresce.',
    full: _ptFull,
  ),
  'en-US': (
    title: 'Habloom: daily habits',
    short: 'Grow 1% every day: habits, streaks and a garden that blooms.',
    full: _enFull,
  ),
};

const _ptFull =
    'Pequenas ações, repetidas todos os dias, viram grandes mudanças. '
    'O Habloom ajuda você a criar hábitos e acompanhar cada dia, sem conta e '
    'sem complicação.\n'
    '\n'
    '<b>Marque seus hábitos em segundos</b>\n'
    'Abra o app, toque nos hábitos que você cumpriu hoje e veja seu progresso '
    'do dia crescer.\n'
    '\n'
    '<b>Uma sequência que perdoa</b>\n'
    'Cada dia cumprido aumenta sua sequência. Um dia ruim não apaga tudo: o '
    'escudo segura algumas faltas e fica mais forte com 21 e 66 dias '
    'seguidos.\n'
    '\n'
    '<b>Seu mês vira um jardim</b>\n'
    'Na agenda, cada dia floresce conforme você cumpre seus hábitos: terra, '
    'broto, folhas e flor.\n'
    '\n'
    '<b>Métricas honestas</b>\n'
    'Taxa de conclusão por semana, mês e ano, recorde de sequência e os dias '
    'em que você mais falha.\n'
    '\n'
    '<b>Lembretes no seu horário</b>\n'
    'Receba um aviso só nos dias do hábito, no horário que você escolher.\n'
    '\n'
    '<b>Seus dados ficam com você</b>\n'
    'Sem login e sem anúncios. Tudo fica no seu celular, e você pode exportar '
    'e importar um backup quando quiser.';

const _enFull =
    'Small actions, repeated every day, become big changes. Habloom helps '
    'you build habits and follow every day, with no account and no fuss.\n'
    '\n'
    '<b>Check off your habits in seconds</b>\n'
    "Open the app, tap the habits you did today and watch your day's "
    'progress grow.\n'
    '\n'
    '<b>A streak that forgives</b>\n'
    'Every day you complete grows your streak. One bad day '
    "doesn't erase it all: the shield covers a few misses and gets stronger "
    'at 21 and 66 days in a row.\n'
    '\n'
    '<b>Your month becomes a garden</b>\n'
    'In the agenda, each day blooms as you complete your habits: soil, '
    'sprout, leaves and flower.\n'
    '\n'
    '<b>Honest metrics</b>\n'
    'Completion rate by week, month and year, your best streak and the days '
    'you miss most.\n'
    '\n'
    '<b>Reminders on your schedule</b>\n'
    "Get a nudge only on the habit's days, at the time you choose.\n"
    '\n'
    '<b>Your data stays with you</b>\n'
    'No login and no ads. Everything stays on your phone, and you can export '
    'and import a backup whenever you want.';
