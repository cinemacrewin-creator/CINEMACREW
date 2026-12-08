import 'package:flutter/material.dart';

import '../models/craft_category.dart';
import 'sample_media.dart';

final List<CraftCategory> mockCategories = [
  _c('actors', 'Actors', 'Actor', Icons.theater_comedy_outlined, 'corridor', 'Leads, character artists & theatre talent'),
  _c('directors', 'Directors', 'Director', Icons.movie_creation_outlined, 'clapper', 'Feature, series & ad-film directors'),
  _c('assistant_directors', 'Assistant Directors', 'Assistant Director', Icons.assignment_ind_outlined, 'slate', 'First ADs, second ADs & script supervisors'),
  _c('cinematographers', 'Cinematographers', 'Cinematographer', Icons.videocam_outlined, 'camera_lens', 'DOPs, camera operators & focus pullers'),
  _c('editors', 'Editors', 'Editor', Icons.content_cut, 'editing', 'Offline, online & trailer editors'),
  _c('writers', 'Writers', 'Writer', Icons.edit_note, 'desk', 'Story, dialogue & development writers'),
  _c('screenwriters', 'Screenwriters', 'Screenwriter', Icons.description_outlined, 'pen', 'Feature & long-form screenplay writers'),
  _c('producers', 'Producers', 'Producer', Icons.account_balance_outlined, 'theatre', 'Creative, line & executive producers'),
  _c('music_directors', 'Music Directors', 'Music Director', Icons.piano, 'studio', 'Composers, arrangers & score producers'),
  _c('singers', 'Singers', 'Singer', Icons.mic_none, 'mic', 'Playback & dubbing vocalists'),
  _c('lyricists', 'Lyricists', 'Lyricist', Icons.lyrics_outlined, 'neon_sign', 'Song writers across languages'),
  _c('dancers', 'Dancers', 'Dancer', Icons.accessibility_new, 'ballet', 'Classical, contemporary & ensemble dancers'),
  _c('choreographers', 'Choreographers', 'Choreographer', Icons.emoji_people, 'dancer', 'Song & action-sequence choreographers'),
  _c('art_directors', 'Art Directors', 'Art Director', Icons.palette_outlined, 'paint', 'Set decoration & art department leads'),
  _c('costume_designers', 'Costume Designers', 'Costume Designer', Icons.checkroom, 'wardrobe', 'Period, contemporary & character wardrobe'),
  _c('makeup_artists', 'Makeup Artists', 'Makeup Artist', Icons.brush_outlined, 'makeup', 'Beauty, prosthetics & SFX makeup'),
  _c('hairstylists', 'Hairstylists', 'Hairstylist', Icons.face_retouching_natural, 'makeup_brushes', 'Period hair, wigs & continuity styling'),
  _c('production_designers', 'Production Designers', 'Production Designer', Icons.architecture, 'heritage', 'World-building & visual design heads'),
  _c('sound_designers', 'Sound Designers', 'Sound Designer', Icons.graphic_eq, 'music_room', 'Location sound, Foley & re-recording'),
  _c('vfx_artists', 'VFX Artists', 'VFX Artist', Icons.auto_awesome, 'retro_tech', 'Compositing, CG & virtual production'),
  _c('stunt_coordinators', 'Stunt Coordinators', 'Stunt Coordinator', Icons.sports_martial_arts, 'road', 'Action design & stunt performers'),
  _c('photographers', 'Photographers', 'Photographer', Icons.photo_camera_outlined, 'camera_top', 'Stills, BTS & poster photography'),
  _c('public_relations', 'Public Relations', 'PR Specialist', Icons.campaign_outlined, 'audience', 'Film publicity & talent management'),
  _c('other_technicians', 'Other Film Technicians', 'Film Technician', Icons.handyman_outlined, 'projector', 'Gaffers, grips, DITs & spot crew'),
];

CraftCategory _c(String id, String name, String singular, IconData icon, String cover, String blurb) =>
    CraftCategory(id: id, name: name, singular: singular, icon: icon, cover: SampleMedia.work(cover), blurb: blurb);
