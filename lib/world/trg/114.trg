#11400
Wandering Traders: Mob setup~
0 n 100 14
L b 11400
L b 11401
L b 11404
L c 11400
L r 11400
L r 11401
L r 11402
L r 11403
L r 11405
L r 11406
L r 11407
L r 11408
L r 11409
L r 11410
~
* remove inside portal
set portal %self.room.contents(11400)%
if %portal%
  %purge% %portal%
end
* relocate
if !%instance.location%
  halt
end
mgoto %instance.location%
set room %self.room%
* portal
set portal %room.contents(11400)%
if %portal%
  %purge% %portal%
end
* tent
%load% veh 11400
* terrier
%load% mob 11401 ally
set dog %room.people(11401)%
* wandering merchant
%load% mob 11404
set wander %room.people(11404)%
if %wander%
  %force% %wander% mmove
  %force% %wander% mmove
end
* random accessory
if %random.3% != 3
  eval vnum 11401 + %random.10% - 1
  %load% veh %vnum%
end
~
#11401
Wandering Traders: Mob greetings~
0 g 100 2
L b 11401
L v 11400
~
if !%actor.is_pc%
  halt
end
switch %self.vnum%
  case 11401
    * terrier
    if !%actor.has_reputation(11400,Liked)%
      nop %self.add_mob_flag(SILENT)%
      wait 1
      %echo% ~%self% stands up and barks at ~%actor%.
      wait 2 sec
      %echo% ~%self% barks loudly.
      if !%actor.has_reputation(11400,Neutral)%
        wait 2 sec
        %echo% ~%self% barks loudly.
        wait 2 sec
        %echo% ~%self% barks loudly.
      end
      wait 2 sec
      if !%self.fighting% && !%self.disabled%
        %echo% ~%self% sits back down.
      end
      nop %self.remove_mob_flag(SILENT)%
    end
  break
done
~
#11402
Wandering Traders: Buy trigger to gain reputation or reward~
0 c 0 4
L c 11459
L v 11400
L y 11401
L y 11402
buy~
return 0
* price of buying the compass that finds the trader
set compass_price 100
* prevent stacking if in the same room
if %self.room.people(11400)% && %self.vnum% != 11400
  halt
end
* gain reputation
set obj %actor.inventory%
wait 0
if %obj% != %actor.inventory%
  nop %actor.gain_reputation(11400,10)%
end
* compass payback
if %self.vnum% == 11400
  set obj %actor.inventory(11459)%
  set found 0
  while %obj% && !%found%
    if %obj.vnum% == 11459 && !%obj.var(buyback)%
      set buyback 1
      remote buyback %obj.id%
      %send% %actor% ~%self% gives you back the %compass_price% miscellaneous coins you spent on @%obj% and thanks you for visiting.
      nop %actor.give_coins(%compass_price%)%
      set found 1
    end
    set obj %obj.next_in_list%
  done
end
* start goals
if %actor.empire%
  nop %actor.empire.start_progress(11401)%
  nop %actor.empire.start_progress(11402)%
end
~
#11403
Wandering Traders: Sleeping pass required~
2 g 100 3
L b 11400
L b 11401
L c 11403
~
set tent %room.in_vehicle%
if !%tent% || %actor.is_npc% || %method% != enter
  halt
end
*
if !%tent.room.people(11400)% && !%tent.room.people(11401)%
  * no guards
  halt
end
*
if !%actor.inventory(11403)%
  %send% %actor% You can't use the tent without a sleeping pass.
  return 0
end
~
#11404
Wandering Traders: Death trigger~
0 f 100 1
L c 11404
~
if %instance.start%
  %load% obj 11404 %instance.start%
end
~
#11405
Wandering Traders: Mob pre-greet for bodyguard~
0 C 100 5
L b 11400
L b 11410
L b 11415
L b 11416
L v 11400
~
if %actor.is_npc% && %self.vnum% == 11400
  if !%actor.leader% && !%actor.mob_flagged(HUMAN)%
    * deny
    return 0
  end
elseif %actor.is_pc% && !%actor.has_reputation(11400,Disliked)%
  * which bodyguard
  if %self.vnum% == 11415
    set guard 11416
  else
    set guard 11410
  end
  * check and load guard
  if !%self.room.people(%guard%)%
    %load% mob %guard% ally
    if %self.room.players_present%
      %echo% ~%self.room.people% arrives.
    end
  end
end
~
#11406
Wandering Traders: Vehicle destroyed~
5 f 100 2
L b 11400
L r 11400
~
if %method% != despawn && %instance.name% == Wandering Traders
  %adventurecomplete%
end
* restring mob?
set mob %self.room.people(11400)%
if %mob%
  %mod% %mob% longdesc A trader is packing up. (list)
  %mod% %mob% lookdesc The sun-worn trader is packing up to leave.
end
~
#11407
Wandering Traders: Burning tents is a crime~
5 c 0 4
L b 11400
L b 11401
L b 11410
L f 11410
burn~
* always return 0
return 0
if %actor.veh_target(%arg.argument1%)% != %self%
  halt
end
wait 0
if %self.is_flagged(ON-FIRE)% && %actor.room% == %self.room%
  set attacked 0
  * have bodyguard or dog attack
  set mob %self.room.people(11410)%
  if !%mob%
    set mob %self.room.people(11401)%
  end
  if %mob%
    if !%mob.fighting% && !%mob.disabled%
      %force% %mob% maggro %actor%
      set attacked 1
    end
  end
  * and the trader...
  set trader %self.room.people(11400)%
  if %trader%
    * extinguish script
    attach 11410 %trader.id%
    * attack
    if !%attacked% && !%trader.fighting% && !%trader.disabled%
      %force% %trader% maggro %actor%
    end
  end
end
~
#11408
Wandering Traders: Prevent designate~
2 c 0 0
designate redesignate~
%send% %actor% You can't designate anything here. Try upstairs.
return 1
~
#11409
Wandering Traders: Square tower setup~
2 o 100 2
L e 11409
L f 11409
~
if !%room.up(room)%
  %door% %room% up add 11409
end
detach 11409 %room.id%
~
#11410
Wandering Traders: Extinguish the tent~
0 ab 90 2
L f 11410
L r 11400
~
if %self.fighting% || %self.disabled%
  halt
end
*
set tent %self.room.vehicles(11400)%
if %tent% && %tent.is_flagged(ON-FIRE)%
  %echo% ~%self% puts out the fire on the tent with a small charm from ^%self% pocket.
  nop %tent.extinguish%
else
  * no trouble
  detach 11410 %self.id%
end
~
#11411
Wandering Traders: Sell items to traders~
0 c 0 19
L b 11400
L b 11404
L b 11415
L v 11400
L w 6000
L w 6015
L w 6025
L w 6050
L w 6075
L w 6090
L w 6320
L w 6400
L w 6520
L w 6540
L w 6560
L w 6600
L w 6700
L w 6800
L w 6880
sell~
* usage: sell <item | all>
set component_list 6000,6015,6025,6050,6075,6090,6320,6400,6520,6540,6560,6600,6700,6800,6880
*
switch %self.vnum%
  case 11400
    * seated trader
    set max 1000
    set price 10
  break
  case 11404
    * wandering trader
    set max 500
    set price 10
  break
  case 11415
    * spawned trader
    set max 50
    set price 5
  break
done
*
if !%arg%
  %send% %actor% Sell what?
elseif !%actor.has_reputation(11400,Neutral)%
  * low rep
  %send% %actor% ~%self% isn't interested in buying anything from you.
elseif %self.var(spent,0)% >= %max%
  %send% %actor% ~%self% apologizes and explains that &%self% isn't buying anything else right now.
elseif %arg% == all
  * sell any/all
  set spent %self.var(spent,0)%
  set sold 0
  set kept 0
  set obj %actor.inventory%
  while %obj% && (%spent% + %sold% * %price%) < %max%
    set next_obj %obj.next_in_list%
    if %obj.is_component(%component_list%)%
      if %obj.is_flagged(*KEEP)%
        set kept 1
      else
        %send% %actor% # You sell @%obj% to ~%self% for %price% miscellaneous coins.
        %echoaround% %actor% # ~%actor% sells @%obj% to ~%self% for %price% miscellaneous coins.
        nop %actor.give_coins(%price%)%
        %purge% %obj%
        eval sold %sold% + 1
      end
    end
    set obj %next_obj%
  done
  *
  eval spent %self.var(spent,0)% + (%price% * %sold%)
  remote spent %self.id%
  *
  if %sold% > 1
    %send% %actor% # You sold %sold% items.
  elseif %sold% == 1
    %send% %actor% # You sold 1 item.
  else
    %send% %actor% You didn't have anything to sell.
  end
else
  * sell 1
  set obj %actor.obj_target_inv(%arg.argument1%)%
  if !%obj%
    %send% %actor% You don't seem to have %arg.ana% %arg.argument1%.
  elseif %obj.is_flagged(*KEEP)%
    %send% %actor% You can't sell an object with a (keep) flag.
  elseif !%obj.is_component(%component_list%)%
    %send% %actor% ~%self% doesn't want to buy @%obj%.
  else
    %send% %actor% You sell @%obj% to ~%self% for %price% miscellaneous coins.
    %echoaround% %actor% ~%actor% sells @%obj% to ~%self% for %price% miscellaneous coins.
    nop %actor.give_coins(%price%)%
    eval spent %self.var(spent,0)% + %price%
    remote spent %self.id%
    %purge% %obj%
  end
end
~
#11412
Wandering Traders: Tent repair~
0 b 5 1
L r 11400
~
set tent %self.room.vehicles(11400)%
if %tent% && %tent.health% < %tent.maxhealth%
  %echo% ~%self% stitches and repairs @%tent%.
  %restore% %tent%
end
~
#11421
Wandering Traders: Learn design folio~
1 c 2 28
L a 11426
L a 11427
L a 11428
L a 11429
L a 11430
L a 11431
L a 11432
L a 11433
L a 11434
L a 11435
L a 11436
L a 11437
L a 11438
L a 11439
L a 11440
L a 11441
L a 11442
L a 11443
L a 11444
L a 11445
L a 11446
L c 11421
L c 11422
L c 11423
L c 11424
L c 11425
L o 170
L o 196
learn~
* Usage: learn <self>
if %actor.obj_target(%arg%)% != %self%
  return 0
  halt
end
* all other cases will return 1
* switch MUST set vnum_list, abil_list, and name_list
switch %self.vnum%
  case 11421
    * a folio of tank weapon designs
    set vnum_list 11426 11427 11428 11429
    set abil_list 196   196   196   196
    set name_list long qiang, heavy knobkerrie, ruan tiebian, and retiarius net
  break
  case 11422
    * a folio of melee weapon designs
    set vnum_list 11430 11431 11432 11433 11434 11435
    set abil_list 196   196   196   196   196   196
    set name_list lacquered katana, piercing katar, iron leopard claw, hardwood olisi, nocturnium macuahuitl, and chui gourd hammer
  break
  case 11423
    * a folio of caster weapon designs
    set vnum_list 11436 11437 11438 11439
    set abil_list 170   170   170   170
    set name_list black pearl lantern, thunder axe staff, death danda, and uplifted feather
  break
  case 11424
    * a folio of healer weapon designs
    set vnum_list 11440 11441 11442 11443
    set abil_list 170   170   170   170
    set name_list jade meridian disk, simurgh feather wand, flint brand scepter, and thunderclap drum
  break
  case 11425
    * a folio of quality tool designs
    set vnum_list 11444 11445 11446
    set abil_list 196   196   196
    set name_list kiri-ono axe, sonbe pick, and tumi knife
  break
  default
    %send% %actor% There's nothing you can learn from this.
    halt
  break
done
* check if the player needs any of them
set any 0
set error 0
set vnum_copy %vnum_list%
while %vnum_copy%
  * pluck first numbers out
  set vnum %vnum_copy.car%
  set vnum_copy %vnum_copy.cdr%
  set abil %abil_list.car%
  set abil_list %abil_list.cdr%
  if !%actor.learned(%vnum%)%
    if %actor.ability(%abil%)%
      set any 1
    else
      set error 1
    end
  end
done
* how'd we do?
if %error% && !%any%
  %send% %actor% You don't have the right ability to learn anything new from @%self%.
  halt
elseif !%any%
  %send% %actor% There aren't any recipes you can learn from @%self%.
  halt
end
* ok go ahead and teach them
while %vnum_list%
  * pluck first numbers out
  set vnum %vnum_list.car%
  set vnum_list %vnum_list.cdr%
  if !%actor.learned(%vnum%)%
    nop %actor.add_learned(%vnum%)%
  end
done
* and report...
%send% %actor% You study @%self% and learn: %name_list%
%echoaround% %actor% ~%actor% studies @%self%.
%purge% %self%
~
#11451
Wandering Traders: Caravaner's finishing oil upgrade~
1 c 2 8
L c 11447
L c 11449
L c 11450
L c 11452
L c 11453
L c 11454
L c 11455
L c 11456
upgrade~
set upgrade_list 11447 11449 11450 11452 11453 11454 11455 11456
*
if !%arg% || building /= %arg.argument1% || vehicle /= %arg.argument1%
  * regular upgrade command
  return 0
  halt
end
* targeting
set target %actor.obj_target_inv(%arg.argument1%)%
if !%target%
  * use regular error message
  return 0
  halt
end
if !(%upgrade_list% ~= %target.vnum%)
  %send% %actor% The caravaner's finishing oil would have no effect on @%target%.
  halt
elseif %target.is_flagged(SUPERIOR)%
  %send% %actor% @%target% is already upgraded; using @%self% would have no benefit.
  halt
end
%send% %actor% You carefully apply the caravaner's finishing oil to @%target%...
%echoaround% %actor% ~%actor% applies @%self% to @%target%...
%echo% @%target% really seems to shine.
* flag
nop %target.flag(SUPERIOR)%
* level update
if %target.is_flagged(BOP)%
  set level %actor.highest_level% + 50
elseif %target.is_flagged(BOE)%
  set level %actor.highest_level% + 25
else
  set level %actor.highest_level%
end
if %level% < %target.level%
  set level %target.level%
end
%scale% %target% %level%
* and clean up
%purge% %self%
~
#11452
Wandering Traders: Unique ring exclusion~
1 j 0 5
L c 11452
L c 11453
L c 11454
L c 11455
L c 11456
~
set ring_list 11452 11453 11454 11455 11456
set ring_pos rfinger lfinger
set pos_list
*
if %ring_list% ~= %self.vnum%
  set pos_list %ring_pos%
  set vnum_list %ring_list%
end
*
if %pos_list% && %vnum_list%
  while %pos_list%
    set pos %pos_list.car%
    set pos_list %pos_list.cdr%
    set obj %actor.eq(%pos%)%
    if %obj%
      if %vnum_list% ~= %obj.vnum%
        * oops
        %send% %actor% You can't equip @%self% while wearing @%obj%.
        return 0
        halt
      end
    end
  done
end
* ok
return 1
~
#11459
Wandering Traders: Compass to seek a trader~
1 c 2 1
L i 11400
use~
if !%arg% || %actor.obj_target(%arg.argument1%)% != %self%
  return 0
  halt
end
* validate current location
set room %self.room%
if %room.rmt_flagged(!LOCATION)%
  %send% %actor% The compass needle spins frantically in a circle.
  halt
end
* find target
set loc %instance.nearest_adventure(11400)%
if !%loc%
  %send% %actor% The compass needle spins frantically in a circle.
  halt
end
* already there?
set distance %room.distance(%loc%)%
if %distance% == 0
  %send% %actor% The compass needle spins slowly in a circle. You're here!
  halt
end
* ok let's point the way
set direction %room.subdirection(%loc%,0,%actor%)%
if !%direction%
  %send% %actor% The compass needle spins frantically in a circle.
elseif %actor.has_tech(Navigation)%
  %send% %actor% The compass points %direction% toward %loc.coords%!
else
  %send% %actor% The compass points %direction%!
end
nop %actor.command_lag(ABILITY)%
~
$
