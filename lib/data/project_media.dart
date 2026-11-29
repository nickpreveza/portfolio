class ProjectMedia {
  const ProjectMedia(this.file, this.caption, {this.hasVideo = false});

  final String file, caption;
  final bool hasVideo;

  String get image => 'assets/media/$file.webp';
  String get video => 'assets/media/$file.webm';
}

const mediaByProject = {
  'museum-exe': [
    ProjectMedia('museum-exe-1', 'Interactive exhibit hall'),
    ProjectMedia('museum-exe-2', 'Indie game exhibit wall'),
    ProjectMedia('museum-exe-3', 'The museum courtyard'),
  ],
  'project-4x': [
    ProjectMedia('project-4x-1', 'A settlement and surrounding tiles'),
    ProjectMedia('project-4x-2', 'A world with multiple biomes'),
    ProjectMedia('project-4x-3', 'The research interface'),
  ],
  'life-origins': [
    ProjectMedia('life-origins-1', 'A dinosaur encounter at sunset'),
    ProjectMedia('life-origins-2', 'Scanning a dinosaur at night'),
    ProjectMedia('life-origins-3', 'A team expedition through the forest'),
  ],
  'peekablock': [
    ProjectMedia('peekablock-1', 'A hide-and-seek round'),
    ProjectMedia('peekablock-2', 'The player creation gallery'),
    ProjectMedia('peekablock-3', 'The disguise editor'),
  ],
  'homeseek': [
    ProjectMedia('homeseek-1', 'An aerial view of the settlement'),
    ProjectMedia('homeseek-2', 'The Dust Devils event'),
    ProjectMedia('homeseek-3', 'The settlement at night'),
  ],
  'project-rogue': [
    ProjectMedia('project-rogue-1', 'The graphics and control settings'),
    ProjectMedia('project-rogue-2', 'The split-screen co-op prototype'),
    ProjectMedia('project-rogue-3', 'The pause and ability interfaces'),
  ],
  'project-link': [
    ProjectMedia('project-link-1', 'The obstacle-dodging microgame'),
    ProjectMedia('project-link-2', 'A blue-lit platforming scene'),
    ProjectMedia('project-link-3', 'The puzzle microgame'),
    ProjectMedia('project-link-4', 'The rhythm microgame'),
  ],
  'project-dark': [
    ProjectMedia('project-dark-1', 'The prototype project dashboard'),
    ProjectMedia('project-dark-2', 'The prototype contract interface'),
    ProjectMedia('project-dark-3', 'The community and media feeds'),
  ],
  'coda': [
    ProjectMedia('coda-1', 'Character artwork for the conductor'),
    ProjectMedia('coda-2', 'A geometric sigil from the game artwork'),
    ProjectMedia('coda-3', 'A second geometric sigil from the game artwork'),
  ],
  'dog-days': [
    ProjectMedia('dog-days-1', 'Combat in a red-lit arena'),
    ProjectMedia('dog-days-2', 'Dog Days gameplay clip', hasVideo: true),
    ProjectMedia('dog-days-3', 'Dog Days combat clip', hasVideo: true),
  ],
  'undelivered': [
    ProjectMedia(
      'undelivered-1',
      'A campsite with signs of its former occupants',
    ),
    ProjectMedia('undelivered-2', 'A path through the abandoned camp'),
    ProjectMedia('undelivered-3', 'An illustration found in the level'),
  ],
  'self': [
    ProjectMedia('self-1', 'An interactive scene about consumption'),
    ProjectMedia('self-2', 'A landscape with towering trees and debris'),
  ],
  'project-lighthouse': [
    ProjectMedia(
      'project-lighthouse-1',
      'The lighthouse in its alternate world',
    ),
    ProjectMedia('project-lighthouse-2', 'The moon over a rocky shoreline'),
  ],
  'botilia-sto-pelago-menu': [
    ProjectMedia(
      'botilia-sto-pelago-menu-1',
      'Tea, soft drinks and juice menu spread',
    ),
    ProjectMedia('botilia-sto-pelago-menu-2', 'Spirits menu spread'),
  ],
  'newfoundland': [
    ProjectMedia('newfoundland-1', 'The full Tabletop Simulator setup'),
    ProjectMedia(
      'newfoundland-2',
      'Fishing boats and storm tokens on the hex board',
    ),
  ],
  'portfolio-site': [
    ProjectMedia('portfolio-site-1', 'The interactive CV homepage'),
    ProjectMedia('portfolio-site-2', 'The Games collection'),
  ],
  'greek-game-dev-index': [
    ProjectMedia('greek-game-dev-index-1', 'The Greek Game Dev Index homepage'),
    ProjectMedia('greek-game-dev-index-2', 'Profiles in the directory grid'),
  ],
};
