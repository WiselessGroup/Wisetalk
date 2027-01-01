// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get brandingTagline => 'Chat de voz e vídeo para a sua comunidade';

  @override
  String get brandingSignIn => 'Entrar';

  @override
  String brandingSignInWith(String provider) {
    return 'Entrar com $provider';
  }

  @override
  String brandingHostedBy(String community) {
    return 'Hospedado por $community.';
  }

  @override
  String get signInServers => 'Servidores';

  @override
  String get signInUnreachable => 'Não foi possível acessar o servidor.';

  @override
  String get tryAgain => 'Tentar de novo';

  @override
  String get cancel => 'Cancelar';

  @override
  String get signInInBrowser => 'Continue no navegador…';

  @override
  String get signInAccountHelp =>
      'Seu nome, sua foto e suas convocações acompanham você em qualquer lugar.';

  @override
  String get signInOr => 'ou';

  @override
  String get signInGuest => 'Entrar como convidado';

  @override
  String get signInGuestName => 'Seu nome';

  @override
  String get signInGuestHelp =>
      'Convidados podem falar e ouvir. Só compartilham vídeo se o convite permitir, e não podem ser chamados.';

  @override
  String get signInJoining => 'Entrando…';

  @override
  String get signInAsGuest => 'Continuar como convidado';

  @override
  String get signInNobody =>
      'Este servidor não está deixando ninguém entrar agora.';

  @override
  String get signInGuestsClosed =>
      'O acesso de convidados está fechado por enquanto.';

  @override
  String get signInEncrypted =>
      'As chamadas têm criptografia de ponta a ponta.';

  @override
  String get signInNameLength => 'Um nome tem de 1 a 32 caracteres.';

  @override
  String get callMute => 'Silenciar';

  @override
  String get callUnmute => 'Ativar som';

  @override
  String talkHold(String key) {
    return 'Segure $key para falar, clique para silenciar';
  }

  @override
  String get talkHoldHere => 'Segure para falar, toque para silenciar';

  @override
  String get talkTalking => 'Estão ouvindo você';

  @override
  String get callCameraOn => 'Ligar câmera';

  @override
  String get callCameraOff => 'Desligar câmera';

  @override
  String get callShareScreen => 'Compartilhar tela';

  @override
  String get callStopSharing => 'Parar de compartilhar';

  @override
  String get callLeave => 'Sair';

  @override
  String get callServiceChannel => 'Chamadas';

  @override
  String get callServiceInCall => 'Em uma chamada de voz';

  @override
  String get callServiceSharing => 'Compartilhando sua tela';

  @override
  String get settingsTitle => 'Configurações';

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String get settingsNicknames => 'Apelidos em vez de nomes';

  @override
  String get settingsNicknamesDetail => 'Só você vê as pessoas assim';

  @override
  String get settingsSystemDefault => 'Padrão do sistema';

  @override
  String get settingsDone => 'Concluído';

  @override
  String chatTitle(String channel) {
    return 'Chat de $channel';
  }

  @override
  String get chatVanishes => 'As mensagens somem 4 h depois da última';

  @override
  String chatClearsInHours(int hours, int minutes) {
    return 'Será apagado em $hours h $minutes min se ninguém escrever';
  }

  @override
  String chatClearsInMinutes(int minutes) {
    return 'Será apagado em $minutes min se ninguém escrever';
  }

  @override
  String get chatClose => 'Fechar chat';

  @override
  String get chatEmpty => 'Nenhuma mensagem ainda. Diga oi!';

  @override
  String get chatLoading => 'Carregando…';

  @override
  String get chatGettingKey => 'Obtendo a chave do chat…';

  @override
  String get chatSendingPicture => 'Enviando a imagem…';

  @override
  String get chatPreparingPicture => 'Preparando a imagem…';

  @override
  String get chatAddPicture => 'Adicionar imagem';

  @override
  String chatMessageTo(String channel) {
    return 'Mensagem em $channel';
  }

  @override
  String get chatSend => 'Enviar';

  @override
  String get chatLocked =>
      'Criptografada com uma chave que este dispositivo não tem: enviada antes de ele entrar no chat.';

  @override
  String get chatGuest => 'convidado';

  @override
  String get chatDeleteMessage => 'Apagar mensagem';

  @override
  String chatMessageOptions(String name) {
    return 'Opções da mensagem de $name';
  }

  @override
  String get chatReply => 'Responder';

  @override
  String get chatCopyText => 'Copiar texto';

  @override
  String get chatOpenLink => 'Abrir link';

  @override
  String get chatCopyLink => 'Copiar link';

  @override
  String get chatCopied => 'Copiado.';

  @override
  String get chatPictureQuoted => 'uma imagem';

  @override
  String get chatSavePicture => 'Salvar imagem';

  @override
  String get chatPictureSaved => 'Imagem salva.';

  @override
  String get chatPictureNotSaved => 'Não foi possível salvar a imagem.';

  @override
  String get chatPictures => 'Imagens';

  @override
  String get chatInvalidMessage =>
      'Uma mensagem tem de 1 a 2000 caracteres, sem caracteres de controle.';

  @override
  String chatPictureNotSent(String reason) {
    return 'A imagem não foi enviada: $reason';
  }

  @override
  String get pictureFailed => 'A imagem não carregou';

  @override
  String get pictureTooLarge => 'Esta imagem é grande demais.';

  @override
  String get pictureUnreadable => 'Não é possível ler esta imagem.';

  @override
  String trustNewDevice(String name) {
    return '$name entrou de um dispositivo novo.';
  }

  @override
  String trustMineAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dispositivos novos entraram na sua conta.',
      many: '$count dispositivos novos entraram na sua conta.',
      one: 'Um dispositivo novo entrou na sua conta.',
    );
    return '$_temp0';
  }

  @override
  String get trustMineChanged =>
      'Atenção: um dispositivo da sua conta chegou com outra chave.';

  @override
  String get personKeyChanged =>
      'Cuidado: a chave do dispositivo desta pessoa mudou.';

  @override
  String get notificationOpen => 'Abrir';

  @override
  String get notificationChannel => 'Mensagens e convocações';

  @override
  String notificationSummonTitle(String caller) {
    return '$caller está chamando você';
  }

  @override
  String notificationSummonBody(String channel) {
    return 'Entre em $channel';
  }

  @override
  String get signInErrorRefused => 'O login foi cancelado.';

  @override
  String get signInErrorExpired => 'O login demorou demais. Tente de novo.';

  @override
  String get signInErrorBanned => 'Esta conta está banida neste servidor.';

  @override
  String get signInErrorUnavailable =>
      'O login com conta não está disponível no momento.';

  @override
  String get signInErrorFailed => 'Falha no login. Tente de novo.';

  @override
  String get signInErrorProviderGone =>
      'Essa forma de login foi desativada neste servidor. Escolha outra.';

  @override
  String get signInErrorLinkedElsewhere =>
      'Esse login já pertence a outra conta. Entre com essa conta.';

  @override
  String get signInErrorLinkNeedsAccount =>
      'Entre primeiro e depois adicione outra forma de login no cliente web.';

  @override
  String get signInErrorDisabled =>
      'Sua conta foi desativada no provedor de login. Peça a quem o administra para reativá-la.';

  @override
  String get signInNoBrowser =>
      'Não foi possível abrir o navegador para entrar.';

  @override
  String get signInBrowserDone =>
      'Você entrou. Pode fechar esta aba e voltar ao Wisetalk.';

  @override
  String get signInBrowserFailed =>
      'Não foi possível entrar. Volte ao Wisetalk para tentar de novo.';

  @override
  String get updatesNotSelfUpdating =>
      'Esta versão do Wisetalk não se atualiza sozinha.';

  @override
  String get updatesCannotCheck =>
      'Não foi possível verificar se há atualizações. Tente mais tarde.';

  @override
  String updatesReady(String version) {
    return 'O Wisetalk $version está pronto: reinicie para atualizar.';
  }

  @override
  String updatesAvailable(String version) {
    return 'O Wisetalk $version saiu: atualize para $version.';
  }

  @override
  String updatesLatest(String version) {
    return 'O Wisetalk $version é a versão mais recente.';
  }

  @override
  String get voiceMutedByModerator =>
      'Um moderador silenciou você, e só ele pode desfazer isso.';

  @override
  String get voiceCameraUnavailable => 'Câmera indisponível.';

  @override
  String get voiceCannotSwitchCamera =>
      'Não foi possível mudar para essa câmera.';

  @override
  String get voiceScreenUnavailable => 'Compartilhamento de tela indisponível.';

  @override
  String get voiceServerMuted => 'Um moderador silenciou você.';

  @override
  String voiceServerMutedBy(String by) {
    return '$by silenciou você.';
  }

  @override
  String get voiceServerUnmuted =>
      'Um moderador tirou seu silenciamento. Ative o microfone quando quiser.';

  @override
  String voiceServerUnmutedBy(String by) {
    return '$by tirou seu silenciamento. Ative o microfone quando quiser.';
  }

  @override
  String voiceKicked(String reason) {
    return 'Você saiu do canal: $reason.';
  }

  @override
  String get voiceCannotConnect => 'Não foi possível conectar ao canal de voz.';

  @override
  String get voiceMicrophoneUnavailable =>
      'Microfone indisponível: você pode ouvir, mas não falar.';

  @override
  String get voiceCleaningFailed =>
      'A limpeza de voz não funciona neste computador. No lugar dela, está ativa uma supressão de ruído mais simples.';

  @override
  String get voiceListenOnly => 'Neste canal você só pode ouvir.';

  @override
  String get videoYou => 'Você';

  @override
  String connectionMilliseconds(int value) {
    return '$value ms';
  }

  @override
  String get connectionSignedOut => 'Sua sessão foi encerrada.';

  @override
  String get apiUnreachable => 'Não foi possível acessar o servidor.';

  @override
  String get apiUnreachableCheck =>
      'Não foi possível acessar o servidor. Verifique o endereço e a sua conexão.';

  @override
  String get apiNotWisetalk => 'Isso não parece um servidor Wisetalk.';

  @override
  String apiRefused(int status) {
    return 'O servidor recusou ($status).';
  }

  @override
  String get desktopComment => 'Chat de voz e vídeo para uma comunidade';

  @override
  String personYou(String name) {
    return '$name (você)';
  }

  @override
  String get personAudioVideoSettings => 'Configurações de áudio e vídeo…';

  @override
  String personVolume(int percent) {
    return 'Volume $percent%';
  }

  @override
  String get personMuteForMe => 'Silenciar para mim';

  @override
  String get personGuest => 'Convidado';

  @override
  String get personUnmuteForMe => 'Ativar som para mim';

  @override
  String get moderationServerMute => 'Silenciar no servidor';

  @override
  String get moderationLiftServerMute => 'Remover silêncio do servidor';

  @override
  String get moderationMove => 'Mover para…';

  @override
  String moderationMoveTitle(String name) {
    return 'Mover $name para';
  }

  @override
  String moderationMovedYou(String by, String channel) {
    return '$by moveu você para $channel.';
  }

  @override
  String get moderationKick => 'Expulsar do canal';

  @override
  String moderationKickGuestTitle(String name) {
    return 'Expulsar $name?';
  }

  @override
  String get moderationKickGuestMessage =>
      'Convidados não têm conta, então por um dia ninguém desse endereço poderá entrar como convidado. Se outras pessoas usam o mesmo endereço, num escritório por exemplo, elas também ficam de fora. Só um administrador pode desfazer isso antes.';

  @override
  String get personMakeServerAdmin => 'Tornar administrador do servidor';

  @override
  String get personRemoveServerAdmin => 'Remover administrador do servidor';

  @override
  String personNowAdmin(String name) {
    return '$name agora é administrador do servidor.';
  }

  @override
  String personNowMember(String name) {
    return '$name agora é membro.';
  }

  @override
  String get moderationBan => 'Banir do servidor…';

  @override
  String moderationBanTitle(String name) {
    return 'Banir $name?';
  }

  @override
  String moderationBanConfirm(String name) {
    return 'Banir $name deste servidor? As sessões terminam na hora.';
  }

  @override
  String get moderationBanAction => 'Banir';

  @override
  String moderationBanned(String name) {
    return '$name foi banido.';
  }

  @override
  String get moderationBanGuest => 'Banir convidado por um dia…';

  @override
  String moderationBanGuestConfirm(String name) {
    return 'Remover $name e bloquear convidados desse endereço por um dia?';
  }

  @override
  String moderationGuestBanned(String name) {
    return '$name saiu; o endereço está bloqueado por um dia.';
  }

  @override
  String channelMakeOwner(String channel) {
    return 'Tornar dono de $channel';
  }

  @override
  String channelRemoveOwner(String channel) {
    return 'Remover como dono de $channel';
  }

  @override
  String channelNewOwner(String name, String channel) {
    return '$name agora é dono de $channel.';
  }

  @override
  String channelNoOwner(String channel) {
    return '$channel não tem mais dono.';
  }

  @override
  String spaceMakeOwner(String space) {
    return 'Tornar dono de $space';
  }

  @override
  String spaceRemoveOwner(String space) {
    return 'Remover como dono de $space';
  }

  @override
  String spaceNewOwner(String name, String space) {
    return '$name agora é dono de $space.';
  }

  @override
  String spaceNoOwner(String space) {
    return '$space não tem mais dono.';
  }

  @override
  String channelAudioStereo(int kbps) {
    return 'Áudio de até $kbps kbps, estéreo';
  }

  @override
  String channelAudioMono(int kbps) {
    return 'Áudio de até $kbps kbps, mono';
  }

  @override
  String get channelJoin => 'Entrar';

  @override
  String get channelOpenChat => 'Abrir chat';

  @override
  String get channelOpenSettings => 'Configurações do canal…';

  @override
  String get channelCopyLink => 'Copiar link do canal';

  @override
  String channelLinkCopied(String channel) {
    return 'Link de $channel copiado.';
  }

  @override
  String get channelNotOpen => 'Esse canal não está aberto para você.';

  @override
  String get linkLeaveTitle => 'Sair desta chamada?';

  @override
  String linkLeaveMessage(String channel) {
    return 'Um link leva a outro lugar. Segui-lo tira você da chamada em $channel.';
  }

  @override
  String get inviteCopyLink => 'Copiar link de convite';

  @override
  String inviteCopied(String channel) {
    return 'Link de convite para $channel copiado.';
  }

  @override
  String inviteCopiedWithKey(String channel) {
    return 'Convite para $channel copiado. Depois que alguém usar, ele deixa qualquer pessoa entrar por 10 minutos; sem uso, vale por um dia.';
  }

  @override
  String inviteCopiedRestricted(String channel) {
    return 'Link de convite para $channel copiado. Só funciona para quem o canal já deixa entrar.';
  }

  @override
  String get inviteCannotCreate => 'Não foi possível criar o convite.';

  @override
  String get inviteWithOptions => 'Convite com opções…';

  @override
  String inviteOptionsTitle(String channel) {
    return 'Convite para $channel';
  }

  @override
  String get inviteWorks => 'Vale';

  @override
  String get inviteDay => 'Até ser usado';

  @override
  String get inviteDayHint =>
      'O link vale por um dia. Depois que alguém usar, ele deixa qualquer pessoa entrar por 10 minutos e para de funcionar.';

  @override
  String inviteDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Por $count dias',
      one: 'Por $count dia',
    );
    return '$_temp0';
  }

  @override
  String get inviteOpenHint =>
      'Até lá, qualquer pessoa com o link entra, não importa quantas o usem. O cliente web mostra os convites de um canal e permite revogá-los.';

  @override
  String get inviteCustom => 'Até o momento escolhido';

  @override
  String get inviteUntil => 'Até';

  @override
  String get inviteVideo => 'Câmera e tela para convidados';

  @override
  String get inviteOlderServer =>
      'Este servidor só cria links de um dia: depois que alguém usa um, ele deixa qualquer pessoa entrar por 10 minutos.';

  @override
  String inviteCopiedUntil(String channel, String when) {
    return 'Convite para $channel copiado. Ele deixa qualquer pessoa entrar até $when.';
  }

  @override
  String inviteJoined(String channel) {
    return 'Você entrou em $channel com o microfone desligado.';
  }

  @override
  String get spaceNewChannel => 'Novo canal no espaço…';

  @override
  String get spaceOpenSettings => 'Configurações do espaço…';

  @override
  String get spaceDelete => 'Excluir espaço…';

  @override
  String spaceDeleteConfirm(String space) {
    return 'Excluir o espaço $space? Os canais dele vão para o nível superior.';
  }

  @override
  String get workspaceMoveUp => 'Mover para cima';

  @override
  String get workspaceMoveDown => 'Mover para baixo';

  @override
  String get workspaceCannotReorder => 'Não foi possível reordenar.';

  @override
  String channelSettingsKbps(int kbps) {
    return '$kbps kbps';
  }

  @override
  String channelSettingsKbpsSpeech(int kbps) {
    return '$kbps kbps (voz)';
  }

  @override
  String channelSettingsKbpsMusic(int kbps) {
    return '$kbps kbps (música)';
  }

  @override
  String get createNewChannel => 'Novo canal';

  @override
  String get createNewSpace => 'Novo espaço';

  @override
  String get createSubmit => 'Criar';

  @override
  String get createChannel => 'Canal';

  @override
  String get createSpace => 'Espaço';

  @override
  String get createChannelHint =>
      'Uma sala de voz para as pessoas entrarem, com chat próprio.';

  @override
  String get createSpaceHint => 'Uma pasta que agrupa canais na barra lateral.';

  @override
  String get createChannelPlaceholder => 'Time Azul';

  @override
  String get channelSettingsTitle => 'Configurações do canal';

  @override
  String get channelSettingsOwnerHint =>
      'O dono gerencia este canal. Só administradores escolhem quem é o dono.';

  @override
  String channelSettingsDeleteConfirm(String name) {
    return 'Excluir $name? Todos que estiverem dentro serão desconectados.';
  }

  @override
  String get channelSettingsPeopleAndSound => 'Pessoas e som';

  @override
  String get channelSettingsMaxPeople => 'Máximo de pessoas';

  @override
  String get channelSettingsNoLimit => 'Sem limite';

  @override
  String get channelSettingsAudioQuality => 'Qualidade do áudio';

  @override
  String get channelSettingsStereo => 'Estéreo';

  @override
  String get channelSettingsDelete => 'Excluir canal…';

  @override
  String get manageSpace => 'Espaço';

  @override
  String get manageOwner => 'Dono';

  @override
  String get manageAccess => 'Acesso';

  @override
  String get spaceSettingsTitle => 'Configurações do espaço';

  @override
  String get spaceSettingsOwnerHint =>
      'O dono gerencia o espaço e todos os canais dele. Só administradores escolhem quem é o dono.';

  @override
  String get accessAccountsOnly => 'Somente contas';

  @override
  String get accessAccountsOnlyDetail =>
      'Todos que têm conta, inclusive os convidados que têm uma. Para que eles não entrem, use “Somente lista de permissões”.';

  @override
  String get accessWhitelistOnly => 'Somente lista de permissões';

  @override
  String get accessHidden => 'Oculto';

  @override
  String get accessHiddenDetail => 'Invisível para quem não pode entrar';

  @override
  String get accessFromSpace => 'Definido pelo espaço';

  @override
  String summonsTitle(String channel) {
    return 'Chamar para $channel';
  }

  @override
  String get summonsSummon => 'Chamar';

  @override
  String get summonsNickname => 'Apelido';

  @override
  String get summonsNoMatch => 'Ninguém correspondente pode entrar aqui.';

  @override
  String get summonsHint =>
      'A pessoa recebe uma notificação de que você está esperando. Uma vez a cada 5 minutos por pessoa.';

  @override
  String get summonsSearchFailed => 'Não foi possível pesquisar.';

  @override
  String get manageDeviceKey => 'Chave do dispositivo';

  @override
  String manageDeleteTitle(String name) {
    return 'Excluir $name?';
  }

  @override
  String get manageDelete => 'Excluir';

  @override
  String get manageSave => 'Salvar';

  @override
  String get manageName => 'Nome';

  @override
  String get manageNone => 'Nenhum';

  @override
  String get manageNobody => 'Ninguém';

  @override
  String get manageSomeoneElse => 'Outra pessoa';

  @override
  String get manageWhitelistInWeb =>
      'Por enquanto, edite a lista de permissões no cliente web.';

  @override
  String get channelSettingsLimitHint =>
      'Quando o canal está cheio, só quem o gerencia ainda pode entrar. De 1 a 99 pessoas, ou sem limite.';

  @override
  String get spaceSettingsAccessHint =>
      'Estes limites valem para todos os canais do espaço; um canal só pode adicionar os seus. Por enquanto, edite a lista de permissões no cliente web.';

  @override
  String get accessWhitelistOnlyListDetail => 'Só as pessoas e cargos da lista';

  @override
  String get summonsWho => 'Quem?';

  @override
  String get settingsPictures => 'Imagens';

  @override
  String get profileAddPicture => 'Adicionar foto…';

  @override
  String get profileChangePicture => 'Alterar foto…';

  @override
  String get profileRemovePicture => 'Remover foto';

  @override
  String get profileUploadFailed => 'Não foi possível enviar a foto.';

  @override
  String get profileRemoveFailed => 'Não foi possível remover a foto.';

  @override
  String get saveFailed => 'Não foi possível salvar.';

  @override
  String get settingsAudioVideo => 'Áudio e vídeo';

  @override
  String get settingsMicrophone => 'Microfone';

  @override
  String get settingsCamera => 'Câmera';

  @override
  String get settingsOutput => 'Saída';

  @override
  String get settingsSpeakerphone => 'Viva-voz';

  @override
  String get settingsSpeakerphoneDetail =>
      'Desativado, as chamadas saem pelo alto-falante de ouvido. Um headset conectado sempre tem prioridade.';

  @override
  String get microphoneMode => 'Modo do microfone';

  @override
  String get microphoneOpen => 'Aberto';

  @override
  String get microphonePush => 'Apertar para falar';

  @override
  String get microphonePushHint =>
      'Segure a tecla enquanto fala. Você a escolhe em Atalhos.';

  @override
  String get microphonePushHintTouch =>
      'Segure o botão do microfone enquanto fala. Um toque rápido silencia você.';

  @override
  String get settingsVoiceProcessing => 'Processamento de voz';

  @override
  String get settingsVoiceProcessingOff => 'Desativado';

  @override
  String get settingsVoiceProcessingStandard => 'Padrão';

  @override
  String get settingsVoiceProcessingIsolation => 'Isolamento de voz';

  @override
  String get settingsVoiceProcessingOffHint =>
      'O melhor som, mas use fones de ouvido: sem cancelamento de eco, os outros ouvem a própria voz pelos seus alto-falantes.';

  @override
  String get settingsVoiceProcessingStandardHint =>
      'Remove o ruído de fundo e o eco.';

  @override
  String get settingsVoiceProcessingIsolationHint =>
      'Remove o ruído e o eco e contém as vozes próximas enquanto você está em silêncio. Enquanto você fala, elas ainda podem ser ouvidas.';

  @override
  String get settingsCues => 'Sons da coruja';

  @override
  String get settingsCuesDetail =>
      'Uma coruja pia quando alguém entra ou sai e quando algo acontece em um jogo. Os atalhos fazem um clique';

  @override
  String get settingsHowly => 'Voz da Howly';

  @override
  String get settingsHowlyDetail =>
      'A coruja que conduz os jogos. Sem a voz, as falas dela aparecem só por escrito';

  @override
  String get settingsHowlyVolume => 'Volume';

  @override
  String get settingsHowlyLanguage => 'Idioma';

  @override
  String get settingsHowlyFollows => 'Igual ao da interface';

  @override
  String get aboutHowly =>
      'A voz da Howly é sintética, feita com o Qwen3-TTS (Apache-2.0). Não é a voz de nenhuma pessoa real.';

  @override
  String get gamesHowlyName => 'Howly';

  @override
  String get gamesHowlyOpen => 'Howly, a anfitriã';

  @override
  String get gamesHowlyRepeat => 'Repetir';

  @override
  String get gamesHowlyVoice => 'Voz';

  @override
  String get settingsPingAndLoss => 'Mostrar ping e perda';

  @override
  String get settingsPingAndLossDetail =>
      'Ao lado do ícone de conexão em uma chamada';

  @override
  String get deviceTestMicrophone => 'Testar microfone';

  @override
  String get deviceTestMicrophoneDetail => 'Diga algo e a barra se move';

  @override
  String get deviceTestLevel => 'Nível do microfone';

  @override
  String get deviceTestRecord => 'Gravar 5 segundos e ouvir';

  @override
  String get deviceTestRecording => 'Gravando, diga algo…';

  @override
  String get deviceTestPlaying => 'Reproduzindo…';

  @override
  String get deviceTestSound => 'Tocar som de teste';

  @override
  String get deviceTestCamera => 'Testar câmera';

  @override
  String get deviceTestPreview => 'Sua câmera';

  @override
  String get deviceTestHint =>
      'Nada do que você diz ou mostra aqui sai deste dispositivo, e o teste termina quando você fecha as configurações.';

  @override
  String get deviceTestInCall =>
      'Saia da chamada para testar o microfone, os alto-falantes e a câmera.';

  @override
  String get deviceTestMicrophoneFailed =>
      'Não é possível usar o microfone. Verifique se ele está conectado e se o sistema permite que o Wisetalk o use.';

  @override
  String get deviceTestListenFailed =>
      'A gravação não funcionou. Tente de novo ou escolha outra saída.';

  @override
  String get deviceTestSoundFailed => 'O som não tocou. Escolha outra saída.';

  @override
  String get deviceTestCameraFailed =>
      'Não é possível usar a câmera. Verifique se ela está conectada, se nenhum outro app a está usando e se o sistema permite que o Wisetalk a use.';

  @override
  String get settingsSignInMethods => 'Formas de login';

  @override
  String get settingsSignInMethodsHint => 'Adicione ou remova no cliente web.';

  @override
  String get summonsHeader => 'Convocações';

  @override
  String get summonsAllow => 'Outros podem me chamar';

  @override
  String get settingsNotificationsHere => 'Notificações neste dispositivo';

  @override
  String get settingsNotificationsHint =>
      'Aparecem enquanto o Wisetalk está em segundo plano.';

  @override
  String get settingsNotifyMessages => 'Novas mensagens';

  @override
  String get settingsNotifyMessagesDetail =>
      'No chat da sua chamada e nos chats que você abriu';

  @override
  String get settingsNotifySummons => 'Convocações';

  @override
  String get settingsNotifySummonsDetail =>
      'Quando alguém chama você para um canal';

  @override
  String get settingsStayConnected => 'Manter conectado';

  @override
  String get settingsStayConnectedDetail =>
      'As convocações chegam mesmo com o Wisetalk fechado';

  @override
  String get settingsStayConnectedHint =>
      'O Wisetalk mantém uma conexão discreta e uma notificação própria. Alguns celulares o colocam para dormir mesmo assim: no Samsung, tire-o de “Apps em suspensão”; no Xiaomi, ative a inicialização automática.';

  @override
  String get settingsStayConnectedSteps => 'Passos para este celular';

  @override
  String get settingsKeepRunning => 'Continuar rodando ao fechar';

  @override
  String get settingsKeepRunningHint =>
      'Fechar a janela então só a esconde: chamadas e notificações continuam. Abra o Wisetalk de novo pela bandeja ou pela lista de apps.';

  @override
  String get trayOpen => 'Abrir o Wisetalk';

  @override
  String get trayQuit => 'Sair do Wisetalk';

  @override
  String get stayConnectedTitle => 'Wisetalk conectado';

  @override
  String stayConnectedBody(String server) {
    return 'Esperando convocações de $server';
  }

  @override
  String get stayConnectedChannel => 'Conexão ativa';

  @override
  String get batteryTitle => 'Manter o Wisetalk conectado?';

  @override
  String get batteryBody =>
      'O Android coloca apps para dormir para economizar bateria, e uma convocação esperaria até você abrir o Wisetalk. Tire-o da otimização de bateria: ele mantém só uma conexão discreta, alguns kilobytes por hora.';

  @override
  String get batteryLater => 'Agora não';

  @override
  String get batteryContinue => 'Continuar';

  @override
  String get settingsPrivacy => 'Privacidade';

  @override
  String get settingsCrashReports => 'Enviar relatórios de falhas';

  @override
  String get settingsCrashReportsHint =>
      'Quando algo no Wisetalk quebra, conta aos desenvolvedores o que quebrou e onde no código. Nunca suas mensagens, nomes, chaves ou servidores.';

  @override
  String get settingsAbout => 'Sobre';

  @override
  String get settingsShortcuts => 'Atalhos';

  @override
  String get settingsShortcutsRecording =>
      'Pressione as novas teclas. Backspace remove o atalho, Esc mantém o atual.';

  @override
  String get settingsShortcutsGlobal =>
      'Em uma chamada, funcionam com qualquer app em primeiro plano; fora dela, na janela do Wisetalk. Clique em um para alterar.';

  @override
  String get settingsShortcutsWayland =>
      'No Wayland, funcionam só enquanto a janela do Wisetalk está em primeiro plano. Clique em um para alterar.';

  @override
  String get settingsShortcutPressKeys => 'Pressione as teclas…';

  @override
  String get settingsShortcutNone => 'Nenhum';

  @override
  String settingsShortcutTaken(String keys, String action) {
    return '$keys já é “$action”.';
  }

  @override
  String get settingsSystemShortcuts => 'Atalhos em qualquer app';

  @override
  String get settingsSystemShortcutsHint =>
      'Em uma chamada, funcionam com qualquer app em primeiro plano. O sistema atribui as teclas e as guarda nas próprias configurações.';

  @override
  String get settingsSystemShortcutsTalk =>
      'No GNOME, qualquer outra tecla pressionada enquanto você segura a tecla para falar fecha o microfone.';

  @override
  String get settingsSystemShortcutsSetUp => 'Configurar…';

  @override
  String get settingsSystemShortcutsChange =>
      'Alterar nas configurações do sistema…';

  @override
  String get shortcutTalk => 'Tecla para falar';

  @override
  String get shortcutToggleMute => 'Ligar ou desligar microfone';

  @override
  String get shortcutToggleAway => 'Ausente ou de volta';

  @override
  String get shortcutMute => 'Desligar microfone';

  @override
  String get shortcutUnmute => 'Ligar microfone';

  @override
  String get shortcutUnusableKey =>
      'Essa tecla não pode ser usada em um atalho.';

  @override
  String shortcutTyping(String first, String second) {
    return 'Adicione $first ou $second, ou use F1 a F24.';
  }

  @override
  String shortcutReserved(String keys) {
    return '$keys pertence ao sistema ou a todos os apps.';
  }

  @override
  String get sheetDiscardTitle => 'Descartar alterações?';

  @override
  String get sheetDiscardMessage =>
      'O que você mudou aqui ainda não foi salvo.';

  @override
  String get sheetDiscard => 'Descartar';

  @override
  String get sheetKeepEditing => 'Continuar editando';

  @override
  String serversRemoveTitle(String server) {
    return 'Remover $server?';
  }

  @override
  String get serversRemoveMessage =>
      'Este dispositivo sai da conta nele e o esquece. Você pode adicioná-lo de novo pelo endereço.';

  @override
  String get serversRemove => 'Remover';

  @override
  String get serversAddressHelp =>
      'Peça o endereço a quem administra sua comunidade.';

  @override
  String get serversConnecting => 'Conectando…';

  @override
  String get serversConnect => 'Conectar';

  @override
  String get serversWhich => 'Em qual servidor está sua comunidade?';

  @override
  String get serversYours => 'Seus servidores';

  @override
  String get serversAddMenu => 'Adicionar servidor…';

  @override
  String get serversAddTitle => 'Adicionar servidor';

  @override
  String get serversBadAddress =>
      'Digite o endereço de um servidor, como talk.example.com.';

  @override
  String get serversTooNew =>
      'Este servidor é mais novo que este app. Atualize o Wisetalk para entrar.';

  @override
  String get serversTooOld =>
      'Este servidor roda um Wisetalk mais antigo. Peça aos administradores para atualizá-lo.';

  @override
  String serversTooOldVersion(String version) {
    return 'Este servidor roda um Wisetalk mais antigo ($version). Peça aos administradores para atualizá-lo.';
  }

  @override
  String get serversAddress => 'Endereço';

  @override
  String get serversMore => 'Mais';

  @override
  String get serversRemoveServer => 'Remover servidor';

  @override
  String get channelSomeChannel => 'um canal';

  @override
  String workspaceMessageTitle(String name, String channel) {
    return '$name em $channel';
  }

  @override
  String get workspaceMessageEncrypted =>
      'Escreveu uma mensagem criptografada.';

  @override
  String get workspaceMessagePicture => 'Enviou uma imagem.';

  @override
  String summonPushed(String name) {
    return '$name recebeu uma notificação.';
  }

  @override
  String get summonPushedSomeone => 'Notificação enviada.';

  @override
  String summonNotPushed(String name) {
    return 'Você chamou $name. As notificações estão desativadas, então só um Wisetalk aberto vai mostrar.';
  }

  @override
  String get summonNotPushedSomeone =>
      'Chamado enviado. As notificações estão desativadas, então só um Wisetalk aberto vai mostrar.';

  @override
  String summonReceived(String from, String channel) {
    return '$from está chamando você para $channel.';
  }

  @override
  String get workspaceRoleChangedOwner => 'Seu papel no servidor agora é dono.';

  @override
  String get workspaceRoleChangedAdmin =>
      'Seu papel no servidor agora é administrador.';

  @override
  String get workspaceRoleChangedModerator =>
      'Seu papel no servidor agora é moderador.';

  @override
  String get workspaceRoleChangedMember =>
      'Seu papel no servidor agora é membro.';

  @override
  String get workspaceRoleChangedGuest =>
      'Seu papel no servidor agora é convidado.';

  @override
  String get takeOverTitle => 'Entrar por este dispositivo?';

  @override
  String takeOverSameChannel(String channel) {
    return 'Você já está em $channel em outro dispositivo ou aba. Entrar em $channel aqui tira você da chamada de lá.';
  }

  @override
  String takeOverOtherChannel(String there, String here) {
    return 'Você está em $there em outro dispositivo ou aba. Entrar em $here aqui tira você da chamada de lá.';
  }

  @override
  String get takeOverElsewhere =>
      'Você está em uma chamada em outro dispositivo ou aba. Entrar aqui tira você da chamada de lá.';

  @override
  String get takeOverJoinHere => 'Entrar aqui';

  @override
  String get workspaceShowChannels => 'Mostrar canais';

  @override
  String get workspaceHideChannels => 'Ocultar canais';

  @override
  String workspaceInVoice(int count) {
    return '$count na voz';
  }

  @override
  String get workspaceCreateTitle => 'Novo canal ou espaço';

  @override
  String get workspaceStatusConnecting => 'Conectando…';

  @override
  String get workspaceStatusOffline => 'Offline…';

  @override
  String get workspaceEmptyAdmin =>
      'Nenhum canal ainda. Crie um com o botão +.';

  @override
  String get workspaceEmpty =>
      'Nenhum canal ainda. Um administrador pode adicionar.';

  @override
  String get workspaceMore => 'Mais';

  @override
  String get workspaceCheckForUpdates => 'Verificar atualizações';

  @override
  String get workspaceChangeServer => 'Trocar de servidor';

  @override
  String get workspaceSignOut => 'Sair';

  @override
  String get personMutedForYou => 'Silenciado para você';

  @override
  String get awayTitle => 'Ausente';

  @override
  String get awayDescription => 'Ausente: microfone e som desligados';

  @override
  String get handRaise => 'Levantar a mão';

  @override
  String get handLower => 'Abaixar a mão';

  @override
  String get handRaised => 'Mão levantada';

  @override
  String get callMutedByModerator => 'Silenciado por um moderador';

  @override
  String workspaceDrag(String name) {
    return 'Arrastar $name';
  }

  @override
  String get workspaceDropEndHint =>
      'Solte aqui para mover para o fim da lista';

  @override
  String workspaceUpdateDownloaded(String version) {
    return 'O Wisetalk $version foi baixado';
  }

  @override
  String workspaceUpdateOut(String version) {
    return 'Saiu o Wisetalk $version';
  }

  @override
  String get workspaceRestartToUpdate => 'Reiniciar para atualizar';

  @override
  String workspaceUpdateTo(String version) {
    return 'Atualizar para $version';
  }

  @override
  String get workspaceWelcomeTitle => 'Escolha um canal de voz';

  @override
  String get workspaceWelcomeHint => 'Clique em um canal para entrar.';

  @override
  String get callJoining => 'Entrando…';

  @override
  String get callWaitingForKey => 'Aguardando a chave da chamada…';

  @override
  String get callEncrypted => 'Criptografia de ponta a ponta';

  @override
  String videoScreen(String name) {
    return '$name · tela';
  }

  @override
  String get videoSharing => 'Você está compartilhando a tela';

  @override
  String videoPage(int page, int pages) {
    return 'Página $page de $pages';
  }

  @override
  String get videoPagePrevious => 'Página anterior';

  @override
  String get videoPageNext => 'Próxima página';

  @override
  String get videoFullScreen => 'Tela cheia';

  @override
  String get videoExitFullScreen => 'Sair da tela cheia';

  @override
  String get videoFloat => 'Mostrar sobre outros apps';

  @override
  String get videoDock => 'Voltar ao Wisetalk';

  @override
  String get videoFloatByHand =>
      'Para manter a janela acima das outras, clique com o botão direito na barra de título e ative “Sempre no topo”.';

  @override
  String get connectionExcellent => 'excelente';

  @override
  String get connectionGood => 'boa';

  @override
  String get connectionPoor => 'fraca';

  @override
  String get connectionLost => 'perdida';

  @override
  String get connectionChecking => 'verificando';

  @override
  String connectionStatus(String quality) {
    return 'Conexão: $quality';
  }

  @override
  String get connectionLabel => 'Conexão';

  @override
  String connectionShort(String ping, String loss) {
    return '$ping · $loss de perda';
  }

  @override
  String connectionPingLoss(String ping, String loss) {
    return 'Ping $ping, perda $loss';
  }

  @override
  String get connectionPing => 'Ping';

  @override
  String get connectionOutgoingLoss => 'Perda de saída';

  @override
  String get connectionIncomingLoss => 'Perda de entrada';

  @override
  String get connectionJitter => 'Jitter';

  @override
  String get connectionMicrophone => 'Microfone';

  @override
  String get connectionNotSending => 'Sem envio';

  @override
  String connectionKilobits(int value) {
    return '$value kbps';
  }

  @override
  String get screenShareTitle => 'Compartilhar sua tela';

  @override
  String get screenShareAction => 'Compartilhar';

  @override
  String get screenShareBestFor => 'Ideal para';

  @override
  String get screenShareAndroidHint =>
      'Em seguida, o Android pergunta se você quer compartilhar a tela inteira ou um app.';

  @override
  String get screenShareWaylandHint =>
      'O sistema pergunta qual tela ou janela compartilhar.';

  @override
  String get screenShareText => 'Texto e slides';

  @override
  String get screenShareTextDetail =>
      'Nítido e leve: poucos quadros por segundo.';

  @override
  String get screenShareMotion => 'Vídeos e jogos';

  @override
  String get screenShareMotionDetail =>
      'Fluido: 30 quadros por segundo, mais pesado dos dois lados.';

  @override
  String get screenShareSource => 'Tela ou janela';

  @override
  String get screenShareSound => 'Compartilhar som';

  @override
  String get screenShareSoundWindow => 'Só o app desta janela.';

  @override
  String get screenShareSoundScreen => 'Tudo o que você ouve, sem a chamada.';

  @override
  String get screenShareSoundAny =>
      'O app de uma janela ou, para uma tela, tudo o que você ouve, sem a chamada.';

  @override
  String get screenShareSoundPhone =>
      'Tudo o que toca no celular, sem a chamada. Alguns apps não permitem.';

  @override
  String get screenShareListFailed =>
      'Não foi possível listar telas e janelas.';

  @override
  String get screenShareChooseTitle => 'Escolha uma tela';

  @override
  String get screenShareChooseHint =>
      'Escolha a tela para compartilhar na janela do sistema. O Wisetalk continua usando essa tela até reiniciar. Para escolher sempre e compartilhar só uma janela, instale o plugin PipeWire para GStreamer.';

  @override
  String get soundStream => 'Transmitir som…';

  @override
  String get soundStop => 'Parar de transmitir som';

  @override
  String get soundEnd => 'Parar';

  @override
  String soundTaken(String name) {
    return '$name já está transmitindo som.';
  }

  @override
  String get soundTitle => 'Transmitir som';

  @override
  String get soundStart => 'Transmitir';

  @override
  String get soundPrograms => 'Tocando agora';

  @override
  String get soundOpenPrograms => 'Programas abertos';

  @override
  String get soundEverything => 'Tudo, menos o Wisetalk';

  @override
  String get soundNothing =>
      'Nenhum programa está tocando. Coloque algo para tocar e ele aparecerá aqui.';

  @override
  String get soundHint =>
      'Use fones de ouvido, senão seu microfone vai captar o som de novo. Os outros ouvem o programa no volume definido nele.';

  @override
  String get soundHintMac =>
      'No Mac, o som é transmitido em mono. Enquanto seu microfone está ligado, ele vai misturado à sua voz, e os outros não podem abaixá-lo separadamente. O macOS precisa permitir que o Wisetalk grave a tela.';

  @override
  String get soundName => 'O que está tocando';

  @override
  String get soundOptional => 'Opcional';

  @override
  String get soundScreenFirst =>
      'Sua tela já está sendo compartilhada com som. Pare de compartilhar primeiro.';

  @override
  String get soundFailed => 'Não foi possível transmitir o som.';

  @override
  String get soundQuit =>
      'O programa foi fechado, então sua transmissão de som terminou.';

  @override
  String get soundEnded => 'Sua transmissão de som terminou.';

  @override
  String get soundStrip => 'Transmissão de som';

  @override
  String soundStreams(String name) {
    return '$name está transmitindo som';
  }

  @override
  String get soundYours => 'Você está transmitindo som';

  @override
  String get soundMark => 'Transmitindo som';

  @override
  String get soundVolume => 'Volume da transmissão';

  @override
  String get soundMute => 'Silenciar a transmissão para mim';

  @override
  String get soundUnmute => 'Voltar a ouvir a transmissão';

  @override
  String get problemOnlyManagersStreamSound =>
      'Só quem gerencia o canal pode transmitir som nele.';

  @override
  String get problemSoundTitleLength =>
      'O título pode ter no máximo 60 caracteres.';

  @override
  String get problemNotSignedIn => 'Você não fez login.';

  @override
  String get problemAccountRequired => 'Entre com uma conta primeiro.';

  @override
  String get problemAccountBanned => 'Esta conta está banida.';

  @override
  String get problemSignedOutByProvider =>
      'O provedor de login encerrou sua sessão. Entre de novo.';

  @override
  String get problemServiceAccount =>
      'Este token pertence a um serviço, não a uma pessoa. Entre com a sua própria conta.';

  @override
  String get problemSignInUnavailable =>
      'O provedor de login não está respondendo. Tente de novo em um minuto.';

  @override
  String get problemLastIdentity =>
      'Esta é sua única forma de login. Adicione outra no cliente web antes de removê-la.';

  @override
  String get problemSignInCodeInvalid =>
      'Este código de login não é mais válido. Entre de novo.';

  @override
  String get problemBrowserCheckMissing =>
      'Falta a verificação do navegador. Recarregue e tente de novo.';

  @override
  String get problemBrowserCheckFailed =>
      'A verificação do navegador falhou. Recarregue e tente de novo.';

  @override
  String get problemBrowserCheckExpired =>
      'A verificação do navegador expirou. Tente de novo.';

  @override
  String get problemGuestSignInClosed =>
      'O login de convidados está fechado agora. Entre com uma conta.';

  @override
  String get problemGuestAddressBlocked =>
      'Convidados deste endereço estão bloqueados por um tempo.';

  @override
  String get problemTooManyGuests =>
      'Há convidados demais agora. Tente mais tarde ou entre com uma conta.';

  @override
  String get problemTooManyGuestSignIns =>
      'Logins de convidados demais deste endereço. Tente mais tarde.';

  @override
  String get problemNameBelongsToAccount => 'Este nome pertence a uma conta.';

  @override
  String get problemAccountsCantBeGuests => 'Contas não podem ser convidados.';

  @override
  String get problemNoSuchAccount => 'Esta conta não existe.';

  @override
  String get problemNoSuchChannel => 'Este canal não existe mais.';

  @override
  String get problemNoSuchSpace => 'Este espaço não existe mais.';

  @override
  String get problemNoSuchEmoji => 'Este emoji não existe.';

  @override
  String get problemNoSuchGuest => 'Este convidado não está mais on-line.';

  @override
  String get problemNoSuchPicture => 'Esta imagem não existe mais.';

  @override
  String get problemNoSuchMessage => 'Esta mensagem não existe mais.';

  @override
  String get problemNoAvatar => 'Não há foto.';

  @override
  String get problemNotBanned => 'Esta conta não está banida.';

  @override
  String get problemDisplayNameLength => 'Um nome tem de 1 a 32 caracteres.';

  @override
  String get problemChannelNameLength =>
      'Um nome de canal tem de 1 a 64 caracteres.';

  @override
  String get problemSpaceNameLength =>
      'Um nome de espaço tem de 1 a 64 caracteres.';

  @override
  String get problemEmojiNameInvalid =>
      'Um nome de emoji tem de 2 a 32 caracteres entre a–z, 0–9 e _.';

  @override
  String get problemIconInvalid => 'Um ícone é um emoji ou um :custom_emoji:.';

  @override
  String get problemBrandingInvalid =>
      'Os nomes têm até 40 caracteres e o slogan até 120, sem caracteres de controle.';

  @override
  String get problemChannelLimitInvalid =>
      'Um canal comporta de 1 a 99 pessoas ou não tem limite.';

  @override
  String get problemBitrateInvalid =>
      'A taxa de bits do áudio deve ser de 6 a 510 kbit/s.';

  @override
  String get problemPictureType => 'A imagem deve ser PNG, JPEG ou WebP.';

  @override
  String get problemAvatarTooLarge => 'A imagem tem mais de 256 KB.';

  @override
  String get problemEmojiTooLarge => 'A imagem tem mais de 128 KB.';

  @override
  String get problemChatPictureTooLarge => 'Uma imagem pode ter até 20 MB.';

  @override
  String get problemPictureIdTaken => 'Esta imagem já está aqui.';

  @override
  String get problemChatFullOfPictures =>
      'Este chat já tem imagens demais. Espere até ele ser limpo.';

  @override
  String get problemTooManyPictures => 'São imagens demais. Espere um pouco.';

  @override
  String get problemManageNotPerRole =>
      'A permissão de gerenciar não pode ser dada por cargo.';

  @override
  String get problemOwnersHaveEveryPermission =>
      'Donos e administradores sempre têm todas as permissões.';

  @override
  String get problemOneOverridePerRole => 'Só uma regra por cargo.';

  @override
  String get problemWhitelistUnknownAccount =>
      'A lista de permissões cita uma conta que não existe.';

  @override
  String get problemGuestsNeverWhitelisted =>
      'Convidados nunca passam por uma lista de permissões.';

  @override
  String get problemPushSubscriptionInvalid =>
      'O navegador enviou uma inscrição de notificações inválida.';

  @override
  String get problemPushEndpointNotPublic =>
      'O endereço de notificações deve ser um endereço HTTPS público.';

  @override
  String get problemNotAllowedInChannel =>
      'Você não pode fazer isso neste canal.';

  @override
  String get problemMayNotEnter => 'Você não pode entrar neste canal.';

  @override
  String get problemTheyMayNotEnter =>
      'Essa pessoa não pode entrar neste canal.';

  @override
  String get problemMayNotModerate => 'Você não pode moderar este canal.';

  @override
  String get problemCantModerateYourself => 'Você não pode moderar a si mesmo.';

  @override
  String get problemModerateRank =>
      'Você não pode moderar alguém do seu nível ou acima.';

  @override
  String get problemBanRank =>
      'Você não pode banir alguém do seu nível ou acima.';

  @override
  String get problemRoleRank =>
      'Você só pode dar cargos abaixo do seu a pessoas abaixo de você.';

  @override
  String get problemOnlyAdminsManageServer =>
      'Só donos e administradores do servidor gerenciam o servidor.';

  @override
  String get problemOnlyAdminsManageBans =>
      'Só donos e administradores do servidor gerenciam os banimentos.';

  @override
  String get problemOnlyAdminsManageEmoji =>
      'Só donos e administradores do servidor gerenciam emojis personalizados.';

  @override
  String get problemOnlyAdminsManageSpaces =>
      'Só donos e administradores do servidor gerenciam espaços.';

  @override
  String get problemOnlyAdminsChooseChannelOwners =>
      'Só donos e administradores do servidor escolhem os donos dos canais.';

  @override
  String get problemOnlyAdminsChooseSpaceOwners =>
      'Só donos e administradores do servidor escolhem os donos dos espaços.';

  @override
  String get problemOnlySpaceManagersManageSpace =>
      'Só administradores e o dono do espaço podem gerenciá-lo.';

  @override
  String get problemOnlySpaceManagersCreateChannels =>
      'Só administradores, e donos de espaço no próprio espaço, podem criar canais.';

  @override
  String get problemMoveIntoOwnSpace =>
      'Você só pode mover canais para um espaço que você gerencia.';

  @override
  String get problemOnlyModeratorsInvite =>
      'Só quem pode moderar o canal pode criar convites.';

  @override
  String get problemGuestsCantCreateChannels =>
      'Convidados não podem criar canais.';

  @override
  String get problemGuestsCantInvite => 'Convidados não podem convidar.';

  @override
  String get problemGuestsCantBan => 'Convidados não podem banir.';

  @override
  String get problemGuestsCantGetNotifications =>
      'Convidados não podem receber notificações.';

  @override
  String get problemGuestsHaveNoAvatar => 'Convidados não têm foto.';

  @override
  String get problemNotYourDevice => 'Esse dispositivo não é seu.';

  @override
  String get problemDeviceOfAnotherAccount =>
      'Este dispositivo pertence a outra conta.';

  @override
  String get problemOwnMessagesOnly =>
      'Você só pode apagar suas próprias mensagens.';

  @override
  String get problemChannelFull => 'Este canal está lotado.';

  @override
  String get problemInviteUsed => 'Este convite não vale mais. Peça um novo.';

  @override
  String get problemTooManyInvites =>
      'Há convites válidos demais. Revogue alguns ou espere expirarem.';

  @override
  String get problemInviteUntilInvalid =>
      'Um convite pode valer por no máximo 30 dias a partir de agora.';

  @override
  String get problemNoSuchInvite => 'Este convite não existe mais.';

  @override
  String get problemInviteRevoked =>
      'O convite com que você entrou foi revogado.';

  @override
  String get problemJoinChannelFirst => 'Entre no canal primeiro.';

  @override
  String get problemNotInVoice => 'Você não está em um canal de voz.';

  @override
  String get problemNotInThatChannel => 'Você não está nesse canal.';

  @override
  String get problemPersonNotInYourChannel =>
      'Essa pessoa não está no seu canal.';

  @override
  String get problemPersonNotInCall =>
      'Essa pessoa não está na chamada deste canal.';

  @override
  String get problemMoveUnsupported =>
      'O aplicativo dessa pessoa não permite movê-la: ele precisa ser atualizado antes.';

  @override
  String get problemDeviceNotInChannel => 'Esse dispositivo não está no canal.';

  @override
  String get problemDeviceNotOnline =>
      'Esse dispositivo não está on-line ou não pode entrar.';

  @override
  String get problemVoiceNotConfigured =>
      'A voz não está configurada neste servidor.';

  @override
  String get problemSummonNeedsAccount =>
      'Entre com uma conta para chamar alguém.';

  @override
  String get problemCantSummonYourself => 'Você não pode chamar a si mesmo.';

  @override
  String get problemAlreadyHere => 'Essa pessoa já está aqui.';

  @override
  String get problemSummonsOff => 'Essa pessoa desativou as convocações.';

  @override
  String get problemSummonedRecently =>
      'Você chamou essa pessoa há menos de 5 minutos.';

  @override
  String get problemMessageLength => 'Uma mensagem tem de 1 a 2000 caracteres.';

  @override
  String get problemUploadPictureFirst => 'A imagem não foi enviada.';

  @override
  String get problemPictureNotAccepted => 'Este chat não aceita esta imagem.';

  @override
  String get problemChatHasNoKey => 'Este chat ainda não tem chave.';

  @override
  String get problemNobodyHasChatKey =>
      'Ninguém on-line tem a chave deste chat.';

  @override
  String get problemNotCurrentChatKey => 'Essa não é a chave atual do chat.';

  @override
  String get problemChatKeyChanged => 'A chave do chat mudou. Tente de novo.';

  @override
  String get problemEnvelopesForAnotherKey =>
      'As chaves foram seladas para outra chave do chat.';

  @override
  String get problemSealForYourself => 'Sele a chave para você também.';

  @override
  String get problemSealDeviceCount =>
      'Uma chave é selada para 1 a 1000 dispositivos.';

  @override
  String get problemNoLongerAllowed => 'Você não tem mais acesso a este canal.';

  @override
  String get problemJoinedElsewhere => 'Você entrou por outro dispositivo.';

  @override
  String problemKickedBy(String by) {
    return '$by removeu você do canal.';
  }

  @override
  String problemGuestRemovedBy(String by) {
    return '$by removeu você. Convidados do seu endereço ficam bloqueados por um dia.';
  }

  @override
  String get problemBannedFromServer => 'Você foi banido deste servidor.';

  @override
  String get problemGuestSignInClosedByAdmin =>
      'Um administrador fechou o login de convidados.';

  @override
  String get problemHelloFirst =>
      'A conexão não estava pronta. Recarregue a página.';

  @override
  String get problemUnreadableCommand =>
      'O servidor não entendeu isso. Recarregue a página.';

  @override
  String get problemUnsupportedProtocol =>
      'Esta versão do Wisetalk é antiga demais para o servidor. Recarregue a página.';

  @override
  String get problemSlowDown => 'Mais devagar, por favor.';

  @override
  String get problemTooManyCommands =>
      'Ações demais de uma vez. Vá mais devagar.';

  @override
  String get problemGone => 'Isso não existe mais.';

  @override
  String get problemInternal => 'Algo deu errado no servidor.';

  @override
  String get problemTooLarge => 'Isso é grande demais para enviar.';

  @override
  String get problemUnavailable =>
      'O servidor não está respondendo. Tente de novo em um minuto.';

  @override
  String get secretsUnavailable =>
      'O Wisetalk não consegue abrir o armazenamento de senhas do seu sistema, onde ficam seus servidores e chaves. Desbloqueie-o ou reinicie o dispositivo e tente de novo.';

  @override
  String get signOutFailed =>
      'Sua conta ainda está conectada aqui. O Wisetalk não consegue acessar o servidor nem abrir o armazenamento de senhas do seu sistema. Verifique a conexão ou desbloqueie o armazenamento e tente de novo.';

  @override
  String get gamesSpy => 'Espião';

  @override
  String get gamesSpyAbout =>
      'Todos têm a mesma palavra, menos o espião, que blefa e tenta fazer um inocente ser condenado.';

  @override
  String get gamesMafia => 'Máfia';

  @override
  String get gamesMafiaAbout =>
      'À noite, a máfia escolhe uma vítima. De dia, todos conversam e votam em quem é da máfia.';

  @override
  String get gamesWhoAmI => 'Quem sou eu?';

  @override
  String get gamesWhoAmIAbout =>
      'Você vê o personagem de todos, menos o seu, e descobre quem é com perguntas de sim ou não.';

  @override
  String get gamesStart => 'Iniciar um jogo…';

  @override
  String get gamesEnd => 'Encerrar o jogo';

  @override
  String get gamesEndTitle => 'Encerrar o jogo?';

  @override
  String get gamesEndMessage =>
      'A rodada para aqui para todos, e ninguém vence.';

  @override
  String gamesPlayedHere(String game) {
    return 'Jogando agora: $game';
  }

  @override
  String get gamesHushed =>
      'O jogo mantém seu microfone desligado por enquanto';

  @override
  String gamesTable(String game) {
    return 'Mesa: $game';
  }

  @override
  String gamesRound(int count) {
    return 'Rodada $count';
  }

  @override
  String get gamesWatching =>
      'Você está assistindo. As cartas ficam em segredo até o fim da rodada; depois você pode se sentar.';

  @override
  String gamesTimeLeft(String time) {
    return 'Tempo restante: $time';
  }

  @override
  String get gamesTenSeconds => 'Faltam dez segundos';

  @override
  String gamesVotedBy(String names) {
    return 'Votos de $names';
  }

  @override
  String get gamesCardYours => 'Sua carta';

  @override
  String get gamesCardPeek => 'Segure para espiar, toque para virar';

  @override
  String get gamesCardCover => 'Toque para cobrir de novo';

  @override
  String get gamesCardSharing =>
      'Você está compartilhando a tela: outros podem ver sua carta';

  @override
  String get gamesSeatYou => 'Você';

  @override
  String get gamesSeatSeated => 'Na mesa';

  @override
  String get gamesSeatWatching => 'Assistindo';

  @override
  String get gamesSeatDropped =>
      'Caiu a conexão; o lugar fica guardado por um minuto';

  @override
  String get gamesSeatGone => 'Saiu do jogo';

  @override
  String get gamesLobbyReady =>
      'Já há jogadores suficientes. Comece quando quiser.';

  @override
  String get gamesLobbyWait => 'Esperando o início.';

  @override
  String get gamesLobbyStart => 'Começar';

  @override
  String get gamesLobbySitDown => 'Sentar';

  @override
  String get gamesLobbyGetUp => 'Levantar';

  @override
  String get gamesLobbySitHere => 'Sente aqui';

  @override
  String get gamesLobbyFree => 'Livre';

  @override
  String get gamesLobbyFull => 'A mesa está cheia.';

  @override
  String get gamesLobbyChange => 'Alterar…';

  @override
  String get gamesFactsCommissioner => 'Com delegado';

  @override
  String get gamesFactsDoctor => 'Com médico';

  @override
  String gamesFactsNight(String time) {
    return 'A noite dura $time';
  }

  @override
  String get gamesFactsHush => 'Microfones desligados à noite';

  @override
  String get gamesFactsDealPlayers =>
      'Cada um escolhe o personagem de outra pessoa';

  @override
  String get gamesFactsDealRandom => 'Personagens sorteados';

  @override
  String gamesFactsTurn(String time) {
    return '$time por pergunta';
  }

  @override
  String get gamesFactsNoLimit => 'Perguntas sem limite de tempo';

  @override
  String get gamesPresetEverywhere => 'Todos os idiomas';

  @override
  String get gamesLaunchTitle => 'Iniciar um jogo';

  @override
  String get gamesLaunchChangeTitle => 'Alterar o jogo';

  @override
  String get gamesLaunchWhich => 'Jogo';

  @override
  String gamesLaunchPlayers(int min, int max) {
    return '$min a $max jogadores';
  }

  @override
  String gamesLaunchMinutes(int min, int max) {
    return '$min a $max minutos';
  }

  @override
  String get gamesLaunchPreset => 'Predefinição';

  @override
  String get gamesLaunchSearch => 'Buscar';

  @override
  String get gamesLaunchNoMatch => 'Nada encontrado.';

  @override
  String get gamesLaunchNoPresets =>
      'Nenhuma predefinição ativa para este jogo. Um administrador pode adicionar.';

  @override
  String get gamesLaunchLoadFailed =>
      'Não foi possível carregar as predefinições.';

  @override
  String get gamesLaunchSettings => 'Configurações';

  @override
  String get gamesLaunchOpen => 'Abrir a mesa';

  @override
  String get gamesLaunchChange => 'Alterar';

  @override
  String get gamesSetupByPlayers => 'Pelo número de jogadores';

  @override
  String get gamesSetupMinutes => 'Tempo para todas as dicas';

  @override
  String get gamesSetupSpies => 'Espiões';

  @override
  String get gamesSetupSpiesDetail => 'Dois só a partir de 7 jogadores';

  @override
  String get gamesSetupMafia => 'Mafiosos';

  @override
  String get gamesSetupCommissioner => 'Delegado';

  @override
  String get gamesSetupCommissionerDetail => 'Investiga uma pessoa por noite';

  @override
  String get gamesSetupDoctor => 'Médico';

  @override
  String get gamesSetupDoctorDetail => 'Protege uma pessoa por noite';

  @override
  String get gamesSetupWith => 'Sim';

  @override
  String get gamesSetupWithout => 'Não';

  @override
  String get gamesSetupNight => 'Noite';

  @override
  String get gamesSetupDay => 'Dia';

  @override
  String get gamesSetupVote => 'Votação';

  @override
  String get gamesSetupHush => 'Desligar os microfones';

  @override
  String get gamesSetupHushDetail =>
      'À noite para todos; para quem saiu, até o fim';

  @override
  String get gamesSetupDeal => 'Quem escolhe os personagens';

  @override
  String get gamesSetupDealPlayers => 'Os jogadores, uns para os outros';

  @override
  String get gamesSetupDealRandom => 'O acaso';

  @override
  String get gamesSetupOwnWords => 'Personagens próprios';

  @override
  String get gamesSetupOwnWordsDetail =>
      'Dá para escrever qualquer um, mesmo fora da predefinição';

  @override
  String get gamesSetupTurn => 'Tempo por pergunta';

  @override
  String get gamesSetupNoLimit => 'Sem limite';

  @override
  String get gamesMenuTitle => 'Opções do jogo';

  @override
  String get gamesMenuChange => 'Alterar o jogo…';

  @override
  String get gamesMenuLeave => 'Sair do jogo';

  @override
  String get gamesMenuRemove => 'Remover um jogador';

  @override
  String get gamesResultsWinners => 'Vencedores';

  @override
  String get gamesResultsAgain => 'Jogar de novo';

  @override
  String get gamesResultsWait =>
      'Quem conduz o jogo pode começar outra rodada.';

  @override
  String get gamesRulesOpen => 'Como jogar';

  @override
  String gamesRulesTitle(String game) {
    return 'Como jogar: $game';
  }

  @override
  String get gamesRulesSpy1 =>
      'Votem em um tema. Todos recebem uma carta com a mesma palavra desse tema; só a do espião vem sem ela. Em grupos grandes há dois espiões, que não sabem um do outro.';

  @override
  String get gamesRulesSpy2 =>
      'Um de cada vez, deem em voz alta uma dica sobre a palavra, sem dizê-la. Se for vaga demais, você parece o espião; se for clara demais, o espião adivinha.';

  @override
  String get gamesRulesSpy3 =>
      'Depois que todos derem uma dica, você pode acusar alguém, uma vez por rodada. O relógio para e os outros votam. Todos precisam concordar; com dois espiões, um pode discordar. Se vocês condenarem um inocente, o espião vence.';

  @override
  String get gamesRulesSpy4 =>
      'O espião também pode dizer a palavra a qualquer momento: se acertar, vence; se errar, perde. Quando o tempo acaba, há uma última votação. Se ela não pegar um espião, ele vence.';

  @override
  String get gamesRulesMafia1 =>
      'Cada um recebe um papel secreto. A máfia se conhece. Os civis só conhecem a si mesmos.';

  @override
  String get gamesRulesMafia2 =>
      'À noite, a máfia escolhe uma vítima, o delegado investiga alguém e o médico protege alguém. Os civis também tocam em um suspeito, para ninguém se entregar. Na primeira noite ninguém morre.';

  @override
  String get gamesRulesMafia3 =>
      'De dia todos conversam e depois votam em quem deve sair. Em caso de empate há mais uma votação. Se empatar de novo, ninguém sai. Quem sai decide se mostra a carta.';

  @override
  String get gamesRulesMafia4 =>
      'A cidade vence quando não resta nenhum mafioso. A máfia vence quando é tão numerosa quanto todos os outros.';

  @override
  String get gamesRulesWhoAmI1 =>
      'Cada um usa um bilhete com um personagem. Você vê todos, menos o seu.';

  @override
  String get gamesRulesWhoAmI2 =>
      'Na sua vez, pergunte em voz alta algo que se responda com sim ou não. Os outros tocam na resposta. Enquanto a maioria não disser não, você continua.';

  @override
  String get gamesRulesWhoAmI3 =>
      'Quando achar que sabe, dê seu palpite. Se acertar, você vê seu bilhete e garante sua colocação. Se errar, a vez passa.';

  @override
  String get gamesRulesWhoAmI4 =>
      'Quem adivinhar primeiro vence a rodada. O último ainda tem três perguntas antes de todos os bilhetes serem revelados.';

  @override
  String gamesCharacters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personagens',
      one: '$count personagem',
    );
    return '$_temp0';
  }

  @override
  String gamesLobbyMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltam $count jogadores.',
      one: 'Falta um jogador.',
    );
    return '$_temp0';
  }

  @override
  String gamesLobbySeated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count na mesa',
      one: '$count na mesa',
    );
    return '$_temp0';
  }

  @override
  String gamesFactsSpies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count espiões',
      one: 'Um espião',
    );
    return '$_temp0';
  }

  @override
  String gamesFactsMafia(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mafiosos',
      one: 'Um mafioso',
    );
    return '$_temp0';
  }

  @override
  String gamesSeatWins(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Venceu $count rodadas',
      one: 'Venceu $count rodada',
    );
    return '$_temp0';
  }

  @override
  String get problemGameTextInvalid =>
      'Escreva uma linha de até 60 caracteres.';

  @override
  String get gamesNewer =>
      'Este jogo é mais novo que o seu app. Atualize o app para jogar.';

  @override
  String get problemNoSuchPreset =>
      'Esta predefinição não está mais no servidor.';

  @override
  String get problemPresetBuiltIn =>
      'Esta predefinição veio com o servidor: só dá para desativar.';

  @override
  String problemPresetInvalid(String path, String detail) {
    return 'A predefinição não é válida: $path $detail';
  }

  @override
  String get problemTooManyPresets =>
      'Este servidor já tem o máximo de predefinições. Exclua uma primeiro.';

  @override
  String get problemOnlyManagersRunGames =>
      'Só quem gerencia o canal pode conduzir jogos nele.';

  @override
  String get problemGameOff => 'Este jogo está desativado neste servidor.';

  @override
  String get problemNoGame => 'Não há nenhum jogo neste canal.';

  @override
  String get problemGameAlreadyOpen => 'Já há um jogo neste canal.';

  @override
  String get problemGameSetupInvalid =>
      'Essas configurações não servem para o jogo.';

  @override
  String problemGameNeedsPlayers(int min) {
    return 'Ainda faltam jogadores. Este jogo precisa de pelo menos $min.';
  }

  @override
  String problemGameFull(int max) {
    return 'A mesa está cheia. Este jogo aceita até $max jogadores.';
  }

  @override
  String get problemNotAPlayer =>
      'Você está assistindo a este jogo, não jogando.';

  @override
  String get problemNotNow => 'Não dá para fazer isso neste momento do jogo.';

  @override
  String gamesMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutos',
      many: '$count minutos',
      one: '$count minuto',
    );
    return '$_temp0';
  }

  @override
  String gamesSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count segundos',
      many: '$count segundos',
      one: '$count segundo',
    );
    return '$_temp0';
  }

  @override
  String gamesFactsHints(String time) {
    return 'Dicas: $time';
  }

  @override
  String gamesFactsHint(String time) {
    return '$time por dica';
  }

  @override
  String get gamesFactsWords => 'Todos veem a lista de palavras';

  @override
  String get gamesLaunchThemeVote => 'Os jogadores votam no tema à mesa.';

  @override
  String get gamesSetupHint => 'Tempo por dica';

  @override
  String get gamesSetupWords => 'Mostrar todas as palavras';

  @override
  String get gamesSetupWordsDetail =>
      'Todos veem a lista do tema. Mais fácil para o espião';

  @override
  String get gamesSpyDossier => 'Seu dossiê';

  @override
  String gamesSpyTheme(String theme) {
    return 'Tema: $theme';
  }

  @override
  String get gamesSpyCardSpy => 'Você é o espião';

  @override
  String get gamesSpyCardSpyHint =>
      'Na sua vez, diga algo vago que combine com o tema. Faça condenarem um inocente ou adivinhe a palavra.';

  @override
  String gamesSpyCardSaid(String word) {
    return 'Sua palavra: $word.';
  }

  @override
  String get gamesSpyTurnYours => 'Sua vez: dê uma dica';

  @override
  String get gamesSpyTurnHow =>
      'Dê uma dica em voz alta sem dizer a palavra. Está sem palavra? Blefe.';

  @override
  String gamesSpyTurnOther(String name) {
    return '$name dá uma dica';
  }

  @override
  String gamesSpyTurnNext(String name) {
    return 'Depois: $name';
  }

  @override
  String get gamesSpyTurnYouNext => 'Depois é a sua vez. Pense em uma dica.';

  @override
  String get gamesSpyTurnSaid => 'Já disse';

  @override
  String get gamesSpyTurnPass => 'Passar a vez';

  @override
  String get gamesSpyNotesTitle => 'Quem disse o quê';

  @override
  String get gamesSpyNotesPrivate => 'Só você vê suas anotações.';

  @override
  String gamesSpyNotesOf(String name) {
    return 'Sua anotação sobre $name';
  }

  @override
  String get gamesSpyNotesPlaceholder => 'Qual foi a dica?';

  @override
  String get gamesSpyWordsTitle => 'Palavras do tema';

  @override
  String get gamesSpyWordsHint =>
      'Toque em uma palavra para riscá-la. Só você vê as marcas.';

  @override
  String get gamesSpyThemesTitle => 'Votem no tema';

  @override
  String get gamesSpyThemesHint =>
      'Toque no que você quer. Dá para mudar de ideia até o começo.';

  @override
  String get gamesSpyThemesSit => 'Vota quem está sentado à mesa.';

  @override
  String get gamesSpyThemesDefault => 'padrão';

  @override
  String get gamesSpyThemesNone => 'Vale se ninguém votar';

  @override
  String get gamesSpyThemesLeads => 'Está na frente';

  @override
  String gamesSpyThemesLeader(String theme) {
    return '$theme está na frente.';
  }

  @override
  String get gamesSpyThemesTie => 'Empate: a sorte decide';

  @override
  String get gamesSpyAccuseOpen => 'Acusar…';

  @override
  String get gamesSpyAccuseEarly =>
      'Você poderá acusar depois que todos derem uma dica.';

  @override
  String get gamesSpyAccuseOnce =>
      'Você pode acusar alguém uma vez por rodada.';

  @override
  String get gamesSpyAccuseUsed => 'Você já fez sua acusação nesta rodada.';

  @override
  String get gamesSpyAccuseTitle => 'Quem você acusa?';

  @override
  String get gamesSpyAccuseDetail =>
      'Toque em uma pessoa. O relógio para e os outros votam.';

  @override
  String gamesSpyAccusationTitle(String suspect) {
    return '$suspect é espião?';
  }

  @override
  String gamesSpyAccusationBy(String by) {
    return 'A acusação é de $by.';
  }

  @override
  String get gamesSpyAccusationAll => 'Todos têm de concordar.';

  @override
  String get gamesSpyAccusationButOne => 'Um de vocês pode discordar.';

  @override
  String gamesSpyAccusationYou(String by) {
    return '$by acusa você';
  }

  @override
  String get gamesSpyAccusationDefend =>
      'Defenda-se em voz alta enquanto os outros votam.';

  @override
  String gamesSpyAccusationYours(String suspect) {
    return 'Você acusa $suspect';
  }

  @override
  String get gamesSpyAccusationConvince =>
      'Seu voto já conta. Convença os outros.';

  @override
  String gamesSpyAccusationStopped(String time) {
    return 'O relógio parou com $time restantes';
  }

  @override
  String get gamesSpyAccusationChoice => 'Seu voto';

  @override
  String get gamesSpyAccusationYes => 'Sim, é espião';

  @override
  String get gamesSpyAccusationNo => 'Não';

  @override
  String gamesSpyAccusationFailed(String suspect) {
    return 'Faltaram votos contra $suspect. As dicas continuam.';
  }

  @override
  String get gamesSpyGuessOpen => 'Dizer a palavra…';

  @override
  String get gamesSpyVotesTitle => 'Quem já votou';

  @override
  String get gamesSpyVotesIn => 'Já votou';

  @override
  String get gamesSpyVotesWaiting => 'Ainda não votou';

  @override
  String get gamesSpyLastTap =>
      'Toque em uma foto. Quem tiver mais votos é condenado; no empate, o espião escapa.';

  @override
  String get gamesSpyLastVoted =>
      'Seu voto foi registrado. Dá para mudar até que todos votem.';

  @override
  String get gamesSpyLastWatch =>
      'Cada um aponta um suspeito. Quem tiver mais votos é condenado; no empate, o espião escapa.';

  @override
  String get gamesSpyGuessTitle => 'Dizer a palavra';

  @override
  String get gamesSpyGuessLabel => 'A palavra';

  @override
  String get gamesSpyGuessSpy =>
      'A rodada termina com isso. Se você acertar, o espião vence; se errar, vencem os outros.';

  @override
  String get gamesSpyGuessOthers =>
      'Só o espião pode fazer isso; para você nada acontece. Todos têm o botão, para que nenhuma tela entregue o espião.';

  @override
  String get gamesSpyGuessAction => 'Dizer';

  @override
  String gamesSpyJudgeTitle(String name) {
    return '$name é o espião. Vale?';
  }

  @override
  String get gamesSpyJudgeDetail =>
      'Compare a resposta com a palavra da sua carta. Só contam os votos de quem tem a palavra.';

  @override
  String get gamesSpyJudgeWatch =>
      'Os jogadores comparam a resposta com a palavra.';

  @override
  String get gamesSpyJudgeMine => 'Os outros decidem';

  @override
  String get gamesSpyJudgeMineDetail => 'Eles votam se você disse a palavra.';

  @override
  String get gamesSpyJudgeYes => 'Vale';

  @override
  String get gamesSpyJudgeNo => 'Não vale';

  @override
  String get gamesSpyTagAccuse => 'Acusar';

  @override
  String get gamesSpyTagVote => 'Votar';

  @override
  String get gamesSpyTagSuspect => 'Na mira';

  @override
  String get gamesSpyTagSpy => 'Espião';

  @override
  String get gamesSpyEndCaught => 'O espião foi pego';

  @override
  String get gamesSpyEndCalledOff => 'A rodada foi cancelada';

  @override
  String gamesSpyEndConvicted(String player) {
    return 'Os votos acertaram: $player.';
  }

  @override
  String gamesSpyEndInnocent(String player) {
    return 'Os votos foram para $player, que não era espião.';
  }

  @override
  String gamesSpyEndGuessed(String player, String guess) {
    return '$player acertou a palavra: $guess.';
  }

  @override
  String gamesSpyEndWrong(String player, String guess) {
    return '$player errou a palavra: $guess.';
  }

  @override
  String get gamesSpyEndNoVerdict => 'A última votação não chegou a ninguém.';

  @override
  String get gamesSpyEndTooFew =>
      'O espião saiu ou restaram poucos jogadores. Ninguém vence.';

  @override
  String get gamesSpyEndWord => 'A palavra';

  @override
  String get gamesSpyStampSolved => 'Resolvido';

  @override
  String get gamesSpyStampUnsolved => 'Sem solução';

  @override
  String get gamesSpyStampCalledOff => 'Cancelado';

  @override
  String get gamesSpySealed => 'Dossiê lacrado';

  @override
  String get gamesSkipVote => 'Ir para a votação';

  @override
  String get gamesSkipNight => 'Começar a noite';

  @override
  String get gamesSkipWord => 'Encerrar a última palavra';

  @override
  String get gamesSkipQuestions => 'Começar as perguntas';

  @override
  String get gamesSkipQuestion => 'Encerrar esta pergunta';

  @override
  String get gamesSkipTitle => 'Avançar agora?';

  @override
  String get gamesSkipMessage =>
      'Isto termina na hora para todos, não importa quanto tempo falte.';

  @override
  String get gamesSetupTheme => 'Tema se ninguém votar';

  @override
  String get gamesSpyUntilVote => 'até a última votação';

  @override
  String gamesWords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count palavras',
      one: '$count palavra',
    );
    return '$_temp0';
  }

  @override
  String gamesSpyAmong(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count espiões entre vocês',
      one: 'Um espião entre vocês',
    );
    return '$_temp0';
  }

  @override
  String gamesSpyLastTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'O tempo acabou. Quem é espião?',
      one: 'O tempo acabou. Quem é o espião?',
    );
    return '$_temp0';
  }

  @override
  String gamesSpyEndAway(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Os espiões vencem',
      one: 'O espião vence',
    );
    return '$_temp0';
  }

  @override
  String gamesSpyEndSpies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Os espiões',
      one: 'O espião',
    );
    return '$_temp0';
  }

  @override
  String get gamesMafiaRoleCivilian => 'Civil';

  @override
  String get gamesMafiaRoleMafia => 'Máfia';

  @override
  String get gamesMafiaRoleCommissioner => 'Delegado';

  @override
  String get gamesMafiaRoleDoctor => 'Médico';

  @override
  String gamesMafiaRoleIs(String role) {
    return 'Papel: $role';
  }

  @override
  String get gamesMafiaRoleSecret => 'O papel fica em segredo até o fim.';

  @override
  String get gamesMafiaAboutCivilian =>
      'De dia, descubra quem é da máfia e vote para que saia.';

  @override
  String get gamesMafiaAboutMafia =>
      'À noite, escolha quem cai. De dia, passe por civil.';

  @override
  String get gamesMafiaAboutCommissioner =>
      'Investigue uma pessoa por noite. As respostas ficam no seu caderno.';

  @override
  String get gamesMafiaAboutDoctor =>
      'Proteja uma pessoa por noite, ou você mesmo. Nunca a mesma duas vezes seguidas.';

  @override
  String get gamesMafiaCardsTitle => 'As cartas foram dadas';

  @override
  String get gamesMafiaCardsDetail =>
      'Olhe a sua sem que ninguém veja. A noite cai quando todos estiverem prontos.';

  @override
  String get gamesMafiaCardsWatch =>
      'Todos estão olhando suas cartas. A noite cai quando estiverem prontos.';

  @override
  String get gamesMafiaCardsReady => 'Estou pronto';

  @override
  String get gamesMafiaCardsDeck => 'Nesta rodada';

  @override
  String get gamesMafiaReady => 'Pronto';

  @override
  String get gamesMafiaWaiting => 'Esperando os outros.';

  @override
  String gamesMafiaNightTitle(int day) {
    return 'Noite $day';
  }

  @override
  String get gamesMafiaNightAsleep =>
      'A cidade dorme. A manhã chega quando a vela se apagar.';

  @override
  String get gamesMafiaNightMafia => 'Quem a cidade perde esta noite?';

  @override
  String get gamesMafiaNightMafiaTeam =>
      'Quem a cidade perde esta noite? Vocês veem as marcas uns dos outros, e a maioria decide.';

  @override
  String get gamesMafiaNightCommissioner =>
      'Quem você investiga esta noite? De manhã a resposta estará no seu caderno.';

  @override
  String get gamesMafiaNightDoctor => 'Quem você protege esta noite?';

  @override
  String get gamesMafiaNightCivilian =>
      'De quem você suspeita? Não muda nada, mas encobre quem está trabalhando.';

  @override
  String gamesMafiaNightMeetTeam(String names) {
    return 'Vocês estão juntos: $names. Na primeira noite ninguém cai. Marque alguém para combinar um plano.';
  }

  @override
  String get gamesMafiaNightMeetAlone =>
      'Você é o único mafioso. Na primeira noite ninguém cai. Marque qualquer um.';

  @override
  String get gamesMafiaNightMeetDoctor =>
      'Na primeira noite ninguém corre perigo. Toque em qualquer um para não se entregar.';

  @override
  String get gamesMafiaNightPrivate =>
      'Você está compartilhando a tela, então sua tarefa está escrita na carta. Vire-a só quando ninguém estiver olhando.';

  @override
  String get gamesMafiaChange =>
      'Você pode mudar a escolha até o tempo acabar.';

  @override
  String get gamesMafiaTagTeam => 'Com você';

  @override
  String get gamesMafiaTagLastNight => 'Noite passada';

  @override
  String get gamesMafiaDayWaking => 'A cidade acorda';

  @override
  String gamesMafiaDayTitle(int day) {
    return 'Dia $day';
  }

  @override
  String get gamesMafiaDayTalk =>
      'Conversem. A votação começa quando houver gente pronta o bastante.';

  @override
  String get gamesMafiaDayCheck =>
      'Suas investigações estão no caderno. Vire a carta para ler.';

  @override
  String get gamesMafiaDayReady => 'Pronto para votar';

  @override
  String gamesMafiaDayCount(int count, int needed) {
    return 'Prontos: $count de $needed necessários';
  }

  @override
  String get gamesMafiaPaperName => 'Jornal da Manhã';

  @override
  String gamesMafiaPaperKilled(String name) {
    return '$name não acordou';
  }

  @override
  String get gamesMafiaPaperYou => 'Você não acordou';

  @override
  String get gamesMafiaPaperQuiet => 'Todos acordaram';

  @override
  String get gamesMafiaPaperQuietWhy =>
      'Ninguém morreu. O jornal não diz por quê.';

  @override
  String get gamesMafiaPaperFirst =>
      'A máfia se conheceu. A partir da próxima noite, ninguém está a salvo.';

  @override
  String get gamesMafiaVoteTitle => 'Quem sai da cidade?';

  @override
  String get gamesMafiaVoteDetail =>
      'Os votos ficam virados para baixo até a contagem.';

  @override
  String get gamesMafiaVoteAgain => 'Empate. Votem de novo';

  @override
  String gamesMafiaVoteAmong(String names) {
    return 'Só entre $names. Se empatar de novo, ninguém sai.';
  }

  @override
  String get gamesMafiaVoteNobody => 'Ninguém';

  @override
  String get gamesMafiaVoteVoted => 'Votou';

  @override
  String gamesMafiaVoteCount(int count, int all) {
    return 'Votaram: $count de $all';
  }

  @override
  String get gamesMafiaVerdictCounting => 'Contando os votos';

  @override
  String get gamesMafiaVerdictOpen => 'Uma cédula de cada vez.';

  @override
  String gamesMafiaVerdictOut(String name) {
    return '$name sai da cidade';
  }

  @override
  String get gamesMafiaVerdictYou => 'Você sai da cidade';

  @override
  String get gamesMafiaVerdictWord =>
      'A última palavra é dessa pessoa. Deixem que fale.';

  @override
  String get gamesMafiaVerdictYourWord =>
      'A última palavra é sua. Diga antes que a vela se apague.';

  @override
  String get gamesMafiaVerdictNobody => 'Ninguém sai da cidade';

  @override
  String get gamesMafiaVerdictTie => 'Os votos empataram.';

  @override
  String get gamesMafiaVerdictMost => 'A maioria votou para ninguém sair.';

  @override
  String get gamesMafiaVerdictNone => 'Ninguém votou.';

  @override
  String get gamesMafiaFallKilled => 'Morreu à noite';

  @override
  String get gamesMafiaFallVotedOut => 'Saiu na votação';

  @override
  String get gamesMafiaFallLeft => 'Saiu do jogo';

  @override
  String get gamesMafiaFallenYou =>
      'Você está fora da rodada. Veja e ouça: os papéis dos vivos ficam em segredo até o fim.';

  @override
  String get gamesMafiaHushNight =>
      'Seu microfone fica desligado até de manhã.';

  @override
  String get gamesMafiaHushFallen =>
      'Seu microfone fica desligado até o fim da rodada.';

  @override
  String gamesMafiaNotesWith(String names) {
    return 'Com você: $names';
  }

  @override
  String get gamesMafiaNotesAlone => 'Você age sozinho.';

  @override
  String get gamesMafiaNotesEmpty => 'Nenhuma investigação ainda.';

  @override
  String get gamesMafiaNotesNotMafia => 'Não é máfia';

  @override
  String gamesMafiaNotesLastNight(String name) {
    return 'Na noite passada: $name. Esta noite tem que ser outra pessoa.';
  }

  @override
  String get gamesMafiaEndTown => 'A cidade venceu';

  @override
  String get gamesMafiaEndTownWhy => 'Não resta nenhum mafioso.';

  @override
  String get gamesMafiaEndHidden => 'A máfia venceu';

  @override
  String get gamesMafiaEndHiddenWhy =>
      'São tantos quanto todos os outros, e a cidade é deles.';

  @override
  String get gamesMafiaEndNobody => 'Ninguém venceu';

  @override
  String get gamesMafiaEndNobodyWhy =>
      'Três noites e três dias seguidos sem nenhuma perda.';

  @override
  String get gamesMafiaEndRoles => 'Quem era quem';

  @override
  String get gamesMafiaEndStory => 'Como foi';

  @override
  String get gamesMafiaEndChecks => 'Seu caderno';

  @override
  String get gamesMafiaStoryMet => 'A máfia se conheceu. Todos acordaram.';

  @override
  String get gamesMafiaStoryQuietNight => 'Todos acordaram.';

  @override
  String get gamesMafiaStoryQuietDay => 'A cidade não expulsou ninguém.';

  @override
  String gamesMafiaStoryKilled(String name) {
    return '$name não acordou.';
  }

  @override
  String gamesMafiaStoryVotedOut(String name) {
    return 'A cidade votou: $name saiu.';
  }

  @override
  String gamesMafiaStoryLeft(String name) {
    return '$name saiu do jogo.';
  }

  @override
  String gamesMafiaRevealCard(String name) {
    return 'Carta de $name';
  }

  @override
  String get gamesMafiaRevealAsk => 'Mostrar sua carta?';

  @override
  String get gamesMafiaRevealShow => 'Mostrar a carta';

  @override
  String get gamesMafiaRevealHide => 'Manter em segredo';

  @override
  String get gamesMafiaRevealSilence =>
      'Se você não escolher, ela fica oculta.';

  @override
  String gamesMafiaRevealChoosing(String name) {
    return '$name decide se mostra a carta.';
  }

  @override
  String get gamesMafiaHushLeft =>
      'Você saiu da rodada. Seu microfone fica desligado até ela acabar.';

  @override
  String get gamesWhoAnswerYes => 'Sim';

  @override
  String get gamesWhoAnswerNo => 'Não';

  @override
  String get gamesWhoAnswerUnsure => 'Difícil dizer';

  @override
  String get gamesWhoAnswerYours => 'Sua resposta';

  @override
  String get gamesWhoReady => 'Pronto';

  @override
  String gamesWhoReadyCount(int count, int all) {
    return 'Prontos: $count de $all';
  }

  @override
  String get gamesWhoOthers => 'Os outros';

  @override
  String get gamesWhoRoster => 'Quem é quem';

  @override
  String gamesWhoPlace(int place) {
    return '$placeº lugar';
  }

  @override
  String gamesWhoStreak(int count) {
    return '$count seguidas';
  }

  @override
  String get gamesWhoGaveUp => 'Desistiu';

  @override
  String get gamesWhoGiveUp => 'Desistir';

  @override
  String get gamesWhoGiveUpTitle => 'Desistir?';

  @override
  String get gamesWhoGiveUpMessage =>
      'Você verá seu bilhete e continuará respondendo aos outros, mas fica sem colocação nesta rodada.';

  @override
  String get gamesWhoPass => 'Passar a vez';

  @override
  String get gamesWhoSharing =>
      'Você está compartilhando a tela, então os bilhetes estão dobrados. Se abrir um, todos vão ver.';

  @override
  String gamesWhoNoteOf(String name) {
    return 'Bilhete de $name';
  }

  @override
  String get gamesWhoNoteMine => 'escondido de você';

  @override
  String get gamesWhoNoteFolded => 'dobrado';

  @override
  String get gamesWhoNoteMineWhy =>
      'Todos menos você podem ler este bilhete. Pergunte a eles.';

  @override
  String get gamesWhoNoteCovered =>
      'Você está assistindo, então os bilhetes ficam dobrados até o fim da rodada. Assim ninguém dá uma dica sem querer.';

  @override
  String gamesWhoPickTitle(String name) {
    return 'Quem é $name?';
  }

  @override
  String gamesWhoPickDetail(String name) {
    return 'Escolha um personagem e cole o bilhete. Todos vão ler, menos $name.';
  }

  @override
  String get gamesWhoPickSearch => 'Buscar um personagem';

  @override
  String get gamesWhoPickSurprise => 'Me surpreenda';

  @override
  String get gamesWhoPickIdeas => 'Três ideias';

  @override
  String get gamesWhoPickNone => 'Não há personagem com esse nome aqui.';

  @override
  String gamesWhoPickWords(String text) {
    return 'Escrever “$text”';
  }

  @override
  String get gamesWhoPickWordsDetail => 'Fora da lista, com suas palavras';

  @override
  String get gamesWhoPickStick => 'Colar';

  @override
  String get gamesWhoPickLoadFailed =>
      'Não foi possível carregar os personagens.';

  @override
  String gamesWhoPickedTitle(String name) {
    return 'Seu bilhete está em $name';
  }

  @override
  String get gamesWhoPickedDetail =>
      'Você pode trocar até todos ficarem prontos. Alguém aqui também está escolhendo para você.';

  @override
  String get gamesWhoPickedChange => 'Escolher outro';

  @override
  String get gamesWhoWaitTitle => 'Os bilhetes estão sendo escritos';

  @override
  String get gamesWhoWaitDetail =>
      'Cada jogador escolhe um personagem para outra pessoa. As perguntas começam quando todos os bilhetes estiverem colados.';

  @override
  String get gamesWhoTurnMine => 'Sua vez: pergunte em voz alta';

  @override
  String get gamesWhoTurnMineDetail =>
      'Pergunte algo que se responda com sim ou não.';

  @override
  String get gamesWhoTurnYes => 'Disseram que sim. Pergunte mais.';

  @override
  String get gamesWhoTurnUnsure => 'Não souberam dizer. Pergunte outra coisa.';

  @override
  String gamesWhoTurnOther(String name) {
    return '$name pergunta';
  }

  @override
  String get gamesWhoTurnListen => 'Ouça a pergunta e responda.';

  @override
  String get gamesWhoTurnAnswered =>
      'Você pode mudar a resposta até todos responderem.';

  @override
  String get gamesWhoTurnWatch => 'Os jogadores respondem.';

  @override
  String get gamesWhoGuessOpen => 'Já sei quem sou';

  @override
  String get gamesWhoGuessTitle => 'Quem é você?';

  @override
  String get gamesWhoGuessDetail => 'Se errar, a vez passa.';

  @override
  String get gamesWhoGuessSearch => 'Seu palpite';

  @override
  String gamesWhoGuessWords(String text) {
    return 'Dizer “$text”';
  }

  @override
  String get gamesWhoGuessWordsDetail =>
      'Fora da lista: os outros decidem se vale.';

  @override
  String get gamesWhoGuessKnown => 'Você saberá na hora se acertou.';

  @override
  String get gamesWhoGuessSay => 'Sou eu';

  @override
  String get gamesWhoJudgeTitle => 'Vale?';

  @override
  String gamesWhoJudgeDetail(String name) {
    return '$name usou outras palavras. Compare com o bilhete.';
  }

  @override
  String get gamesWhoJudgeWatch => 'Os jogadores comparam com o bilhete.';

  @override
  String get gamesWhoJudgeMine => 'Os outros decidem';

  @override
  String get gamesWhoJudgeMineDetail =>
      'Eles votam se suas palavras combinam com o bilhete.';

  @override
  String get gamesWhoJudgeYes => 'Vale';

  @override
  String get gamesWhoJudgeNo => 'Não vale';

  @override
  String get gamesWhoJudgeVoted => 'Votou';

  @override
  String gamesWhoRevealSays(String guess) {
    return 'Eu sou $guess';
  }

  @override
  String gamesWhoRevealRight(String name, int place) {
    return '$name fica em $placeº lugar';
  }

  @override
  String gamesWhoRevealRightMine(int place) {
    return 'É você. Sua colocação: $place';
  }

  @override
  String gamesWhoRevealWrong(String name) {
    return 'Errou: $name continua procurando';
  }

  @override
  String get gamesWhoRevealWrongMine => 'Não é você. A vez passa.';

  @override
  String gamesWhoRevealNo(String name) {
    return 'A resposta para $name é não';
  }

  @override
  String get gamesWhoRevealNoMine => 'Disseram que não. A vez passa.';

  @override
  String gamesWhoRevealGaveUp(String name) {
    return '$name desiste';
  }

  @override
  String get gamesWhoRevealGaveUpMine => 'Era isto que você era';

  @override
  String get gamesWhoNotebookTitle => 'Meu caderno';

  @override
  String get gamesWhoNotebookOnly => 'Só você vê';

  @override
  String get gamesWhoNotebookNow => 'O que está perguntando?';

  @override
  String get gamesWhoNotebookUnnamed => 'O que você perguntou?';

  @override
  String gamesWhoNotebookNot(String guess) {
    return 'Não é $guess';
  }

  @override
  String get gamesWhoNotebookEmpty =>
      'As respostas às suas perguntas ficam aqui.';

  @override
  String gamesWhoEndFirst(String name) {
    return '$name adivinhou primeiro';
  }

  @override
  String get gamesWhoEndFirstMine => 'Você adivinhou primeiro';

  @override
  String get gamesWhoEndNobody => 'Ninguém adivinhou';

  @override
  String gamesWhoEndYou(String name) {
    return 'No seu bilhete estava: $name.';
  }

  @override
  String get gamesWhoEndNotGuessed => 'Não adivinhou';

  @override
  String gamesWhoSharingPick(String name) {
    return 'Você está compartilhando a tela, então $name pode ver sua escolha.';
  }

  @override
  String gamesWhoQuestions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count perguntas',
      one: '$count pergunta',
    );
    return '$_temp0';
  }

  @override
  String gamesWhoLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Restam $count perguntas.',
      one: 'Resta $count pergunta.',
    );
    return '$_temp0';
  }

  @override
  String gamesWhoEndAfter(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Com $count perguntas',
      one: 'Com $count pergunta',
    );
    return '$_temp0';
  }

  @override
  String gamesWhoPickFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count resultados',
      one: '$count resultado',
    );
    return '$_temp0';
  }

  @override
  String get gamesLeaveTitle => 'Sair do jogo?';

  @override
  String get gamesLeaveMessage => 'Não dá para voltar a esta rodada.';

  @override
  String gamesRemoveTitle(String name) {
    return 'Remover $name?';
  }

  @override
  String get gamesRemoveMessage =>
      'Essa pessoa não poderá voltar a esta rodada.';

  @override
  String get gamesRemoveAction => 'Remover';

  @override
  String gamesLobbyStanding(String names) {
    return 'Ainda fora da mesa: $names';
  }
}
