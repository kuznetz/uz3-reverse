/* PRNTTITL.C - Ultizurk III: The Guildmaster's Quest (v1.3)
 *
 * Intro/title screen: 17 pages of text (128 lines), a key press is
 * awaited after each page.
 *
 * Roughly reconstructed from original\PRNTTITL.EXE (Borland C++ 3.x,
 * small model, BGI, embedded EGAVGA 2.00 driver and GOTHIC font).
 * Original module name (TDInfo): MAITHE.CPP.
 * Locals of main (TDInfo): gdriver, gmode, midx, midy.
 * Call targets (segment 0839): registerbgidriver=03F3, registerbgifont=04AC,
 * initgraph=096A, settextjustify=1648, settextstyle=1689, outtextxy=1F60,
 * cleardevice=0EFD, setcolor=1D92, closegraph=0E53; getch = 0000:77C3.
 *
 * Geometry: x = 5, y = 61; line step 30, first gap on page 1 is 60.
 * Color 14, GOTHIC font, charsize 4, LEFT_TEXT/TOP_TEXT justification.
 *
 * NOTE: not compiled/verified byte-for-byte (Borland C++ toolchain and BGI
 * graphics.lib are not available in this project).
 */

#include <graphics.h>
#include <conio.h>

/* Driver and font embedded into the EXE (registered instead of loading) */
extern unsigned char EGAVGA_driver[];
extern unsigned char gothic_font[];

int main(void)
{
    int gdriver = DETECT, gmode, midx, midy;

    registerbgidriver(EGAVGA_driver);
    registerbgifont(gothic_font);
    initgraph(&gdriver, &gmode, "");

    midx = 5;
    midy = 61;
    settextjustify(LEFT_TEXT, TOP_TEXT);
    cleardevice();
    setcolor(14);
    settextstyle(GOTHIC_FONT, HORIZ_DIR, 4);

    /* --- page 1: 7 lines --- */
    outtextxy(midx, midy, "             You awaken...               "); /* DS:00AB */
    midy = midy + 60;
    outtextxy(midx, midy, " Yet perhaps you still dream. The tale of"); /* DS:00D5 */
    midy = midy + 30;
    outtextxy(midx, midy, "The Great Ultizurkian Underland still    "); /* DS:00FF */
    midy = midy + 30;
    outtextxy(midx, midy, "sings in your mind, as if the voice of   "); /* DS:0129 */
    midy = midy + 30;
    outtextxy(midx, midy, "the bard reaches even here, in your own  "); /* DS:0153 */
    midy = midy + 30;
    outtextxy(midx, midy, "castle. Memories flow through your mind  "); /* DS:017D */
    midy = midy + 30;
    outtextxy(midx, midy, "as you recall how you got here.          "); /* DS:01A7 */
    getch();
    midx = 5;
    midy = 61;
    cleardevice();

    /* --- page 2: 7 lines --- */
    outtextxy(midx, midy, " It seems like a lifetime ago when you  "); /* DS:01D1 */
    midy = midy + 30;
    outtextxy(midx, midy, "first arrived on the shores of a lovely"); /* DS:01FA */
    midy = midy + 30;
    outtextxy(midx, midy, "and mystic land with no name, known only"); /* DS:0222 */
    midy = midy + 30;
    outtextxy(midx, midy, "as The Land of King Eldor. This great   "); /* DS:024B */
    midy = midy + 30;
    outtextxy(midx, midy, "quest pitted you against monstrosities  "); /* DS:0274 */
    midy = midy + 30;
    outtextxy(midx, midy, "so numerous they were as a plague upon  "); /* DS:029D */
    midy = midy + 30;
    outtextxy(midx, midy, "the land. Long and hard did you strive. "); /* DS:02C6 */
    getch();
    midx = 5;
    midy = 61;
    cleardevice();

    /* --- page 3: 7 lines --- */
    outtextxy(midx, midy, " But you emerged victorious, with some   "); /* DS:02EF */
    midy = midy + 30;
    outtextxy(midx, midy, "help from a strange robotic queen. Eldor"); /* DS:0319 */
    midy = midy + 30;
    outtextxy(midx, midy, "did praise your efforts, and even today  "); /* DS:0342 */
    midy = midy + 30;
    outtextxy(midx, midy, "the bards sing this tale, known well as  "); /* DS:036C */
    midy = midy + 30;
    outtextxy(midx, midy, "Ultizurk I: The Grandmaster's Quest.     "); /* DS:0396 */
    midy = midy + 30;
    outtextxy(midx, midy, " But your adventures did not end there. A"); /* DS:03C0 */
    midy = midy + 30;
    outtextxy(midx, midy, "new song was even then being sung.       "); /* DS:03EA */
    getch();
    midx = 5;
    midy = 61;
    cleardevice();

    /* --- page 4: 7 lines --- */
    outtextxy(midx, midy, " Ultizurk II: The ShadowMaster was to be "); /* DS:0414 */
    midy = midy + 30;
    outtextxy(midx, midy, "one of your most memorable adventures.   "); /* DS:043E */
    midy = midy + 30;
    outtextxy(midx, midy, "The Guildmaster had retired, and Dr.     "); /* DS:0468 */
    midy = midy + 30;
    outtextxy(midx, midy, "Dungeon searched the cosmos for a good   "); /* DS:0492 */
    midy = midy + 30;
    outtextxy(midx, midy, "replacement. Two were found, and deemed  "); /* DS:04BC */
    midy = midy + 30;
    outtextxy(midx, midy, "suitable for the job. The ShadowMaster   "); /* DS:04E6 */
    midy = midy + 30;
    outtextxy(midx, midy, "and yourself. You started packing.       "); /* DS:0510 */
    getch();
    midx = 5;
    midy = 61;
    cleardevice();

    /* --- page 5: 7 lines --- */
    outtextxy(midx, midy, " But before you could catch your breath, "); /* DS:053A */
    midy = midy + 30;
    outtextxy(midx, midy, "you were sent to a distant world, in the "); /* DS:0564 */
    midy = midy + 30;
    outtextxy(midx, midy, "Arcturian system of planets, with the    "); /* DS:058E */
    midy = midy + 30;
    outtextxy(midx, midy, "ShadowMaster tagging along. Both of you  "); /* DS:05B8 */
    midy = midy + 30;
    outtextxy(midx, midy, "were grandmaster-level adventurers, yet  "); /* DS:05E2 */
    midy = midy + 30;
    outtextxy(midx, midy, "it was felt that one could outdo the "); /* DS:060C */
    midy = midy + 30;
    outtextxy(midx, midy, "other by returning to earth first.       "); /* DS:0632 */
    getch();
    midx = 5;
    midy = 61;
    cleardevice();

    /* --- page 6: 7 lines --- */
    outtextxy(midx, midy, " By the time the ShadowMaster had found  "); /* DS:065C */
    midy = midy + 30;
    outtextxy(midx, midy, "a secret portal to earth, you had learned"); /* DS:0686 */
    midy = midy + 30;
    outtextxy(midx, midy, "that this planet was populated with a    "); /* DS:06B0 */
    midy = midy + 30;
    outtextxy(midx, midy, "peaceful race of beings who needed your  "); /* DS:06DA */
    midy = midy + 30;
    outtextxy(midx, midy, "help. As a man of honor, you chose to    "); /* DS:0704 */
    midy = midy + 30;
    outtextxy(midx, midy, "stay long enough to help them fix their  "); /* DS:072E */
    midy = midy + 30;
    outtextxy(midx, midy, "water problem. The story finally ended.  "); /* DS:0758 */
    getch();
    midx = 5;
    midy = 61;
    cleardevice();

    /* --- page 7: 7 lines --- */
    outtextxy(midx, midy, "  And as a result of your honorable deed,"); /* DS:0782 */
    midy = midy + 30;
    outtextxy(midx, midy, "it was the ShadowMaster himself who said "); /* DS:07AC */
    midy = midy + 30;
    outtextxy(midx, midy, "you should be Master of The Wizard's     "); /* DS:07D6 */
    midy = midy + 30;
    outtextxy(midx, midy, "Guild, and Dr. Dungeon promoted you.     "); /* DS:0800 */
    midy = midy + 30;
    outtextxy(midx, midy, "The ShadowMaster became Captain of the   "); /* DS:082A */
    midy = midy + 30;
    outtextxy(midx, midy, "Heroe's Guild. At least that's what the  "); /* DS:0854 */
    midy = midy + 30;
    outtextxy(midx, midy, "ShadowMaster calls it!                   "); /* DS:087E */
    getch();
    midx = 5;
    midy = 61;
    cleardevice();

    /* --- page 8: 7 lines --- */
    outtextxy(midx, midy, " It was then that you feel asleep, in   "); /* DS:08A8 */
    midy = midy + 30;
    outtextxy(midx, midy, "your new chambers as GuildMaster. Sleepy "); /* DS:08D1 */
    midy = midy + 30;
    outtextxy(midx, midy, "you were after so many adventures. And   "); /* DS:08FB */
    midy = midy + 30;
    outtextxy(midx, midy, "you know not, even now, if that old green"); /* DS:0925 */
    midy = midy + 30;
    outtextxy(midx, midy, "tome upon your bed was itself a dream, or"); /* DS:094F */
    midy = midy + 30;
    outtextxy(midx, midy, "where it came from. For there appeared to"); /* DS:0979 */
    midy = midy + 30;
    outtextxy(midx, midy, "be a land even Dr. Dungeon did not know. "); /* DS:09A3 */
    getch();
    midx = 5;
    midy = 61;
    cleardevice();

    /* --- page 9: 7 lines --- */
    outtextxy(midx, midy, " Dream or not, you will never forget     "); /* DS:09CD */
    midy = midy + 30;
    outtextxy(midx, midy, "The Great Ultizurkian Underland. Here you"); /* DS:09F7 */
    midy = midy + 30;
    outtextxy(midx, midy, "found a ruler of a world below Eldor's   "); /* DS:0A21 */
    midy = midy + 30;
    outtextxy(midx, midy, "land, Lord Baldwin. His problem was      "); /* DS:0A4B */
    midy = midy + 30;
    outtextxy(midx, midy, "unique in that no one even knew what it  "); /* DS:0A75 */
    midy = midy + 30;
    outtextxy(midx, midy, "was. A strangeness had invaded this      "); /* DS:0A9F */
    midy = midy + 30;
    outtextxy(midx, midy, "dungeon world.                           "); /* DS:0AC9 */
    getch();
    midx = 5;
    midy = 61;
    cleardevice();

    /* --- page 10: 7 lines --- */
    outtextxy(midx, midy, " The people were growing distrustful of  "); /* DS:0AF3 */
    midy = midy + 30;
    outtextxy(midx, midy, "each other. Secret cults were forming.   "); /* DS:0B1D */
    midy = midy + 30;
    outtextxy(midx, midy, "'Somethin aint right in the dungeon.',   "); /* DS:0B47 */
    midy = midy + 30;
    outtextxy(midx, midy, "said Lar, the leader of a kind of        "); /* DS:0B71 */
    midy = midy + 30;
    outtextxy(midx, midy, "rebellion against the unknown evil.      "); /* DS:0B9B */
    midy = midy + 30;
    outtextxy(midx, midy, "A vast quest involving colorful potions  "); /* DS:0BC5 */
    midy = midy + 30;
    outtextxy(midx, midy, "ensued, to a final confrontation.        "); /* DS:0BEF */
    getch();
    midx = 5;
    midy = 61;
    cleardevice();

    /* --- page 11: 7 lines --- */
    outtextxy(midx, midy, " You felt you had to smile, really, for  "); /* DS:0C19 */
    midy = midy + 30;
    outtextxy(midx, midy, "when you reached the mystic pool of      "); /* DS:0C43 */
    midy = midy + 30;
    outtextxy(midx, midy, "rainbows, after a close encounter with   "); /* DS:0C6D */
    midy = midy + 30;
    outtextxy(midx, midy, "Lord Rockmasher of the Cyclops race,     "); /* DS:0C97 */
    midy = midy + 30;
    outtextxy(midx, midy, "the face of evil proved to be a mistake. "); /* DS:0CC1 */
    midy = midy + 30;
    outtextxy(midx, midy, "The Underland people welcomed their new  "); /* DS:0CEB */
    midy = midy + 30;
    outtextxy(midx, midy, "friend, The Rainbow Lord.                "); /* DS:0D15 */
    getch();
    midx = 5;
    midy = 61;
    cleardevice();

    /* --- page 12: 7 lines --- */
    outtextxy(midx, midy, " Yes, now you are awake. And it is time  "); /* DS:0D3F */
    midy = midy + 30;
    outtextxy(midx, midy, "for a vacation. You can't help but smile,"); /* DS:0D69 */
    midy = midy + 30;
    outtextxy(midx, midy, "for Dr. Dungeon has just informed you    "); /* DS:0D93 */
    midy = midy + 30;
    outtextxy(midx, midy, "that Good King Eldor has invited you back"); /* DS:0DBD */
    midy = midy + 30;
    outtextxy(midx, midy, "to his land! This time to explore in     "); /* DS:0DE7 */
    midy = midy + 30;
    outtextxy(midx, midy, "peace. Two of your friends will join you:"); /* DS:0E11 */
    midy = midy + 30;
    outtextxy(midx, midy, "Sammy and Losi.                          "); /* DS:0E3B */
    getch();
    midx = 5;
    midy = 61;
    cleardevice();

    /* --- page 13: 7 lines --- */
    outtextxy(midx, midy, " Sammy you remember from your first quest"); /* DS:0E65 */
    midy = midy + 30;
    outtextxy(midx, midy, "because you had healed him of a rotworm's"); /* DS:0E8F */
    midy = midy + 30;
    outtextxy(midx, midy, "bite. An honorable young fellow he was,  "); /* DS:0EB9 */
    midy = midy + 30;
    outtextxy(midx, midy, "and perhaps grown a bit now, he will make"); /* DS:0EE3 */
    midy = midy + 30;
    outtextxy(midx, midy, "a fine companion. You remembered hearing "); /* DS:0F0D */
    midy = midy + 30;
    outtextxy(midx, midy, "that he planned to become a fighter,     "); /* DS:0F37 */
    midy = midy + 30;
    outtextxy(midx, midy, "perhaps even a knight.                   "); /* DS:0F61 */
    getch();
    midx = 5;
    midy = 61;
    cleardevice();

    /* --- page 14: 11 lines --- */
    outtextxy(midx, midy, " And then there was Losi.                "); /* DS:0F8B */
    midy = midy + 30;
    outtextxy(midx, midy, "Sweet memories filled your mind as you   "); /* DS:0FB5 */
    midy = midy + 30;
    outtextxy(midx, midy, "remembered this fine girl from the       "); /* DS:0FDF */
    midy = midy + 30;
    outtextxy(midx, midy, "Underland. A Siren was she, distant      "); /* DS:1009 */
    midy = midy + 30;
    outtextxy(midx, midy, "relative of the mermaid race, and anxious"); /* DS:1033 */
    midy = midy + 30;
    outtextxy(midx, midy, "she was to join you when next you came   "); /* DS:105D */
    midy = midy + 30;
    outtextxy(midx, midy, "to the land. A land at peace! Would you  "); /* DS:1087 */
    midy = midy + 30;
    outtextxy(midx, midy, "ever express your growing feelings for   "); /* DS:10B1 */
    midy = midy + 30;
    outtextxy(midx, midy, "her? You pondered this as you walked    "); /* DS:10DB */
    midy = midy + 30;
    outtextxy(midx, midy, "down the long hall to Dr. Dungeon's     "); /* DS:1104 */
    midy = midy + 30;
    outtextxy(midx, midy, "laboratory. Time will tell.             "); /* DS:112D */
    getch();
    midx = 5;
    midy = 61;
    cleardevice();

    /* --- page 15: 7 lines --- */
    outtextxy(midx, midy, " You and Losi and Sammy. It would be like"); /* DS:1156 */
    midy = midy + 30;
    outtextxy(midx, midy, "a family. Soon you arrived at the lab.   "); /* DS:1180 */
    midy = midy + 30;
    outtextxy(midx, midy, "Dr. Dungeon had arranged to teleport you "); /* DS:11AA */
    midy = midy + 30;
    outtextxy(midx, midy, "right into the courtyard, where Losi     "); /* DS:11D4 */
    midy = midy + 30;
    outtextxy(midx, midy, "would be waiting. You stepped into the   "); /* DS:11FE */
    midy = midy + 30;
    outtextxy(midx, midy, "portal chamber. Dr. Dungeon bid you good "); /* DS:1228 */
    midy = midy + 30;
    outtextxy(midx, midy, "luck, then pressed the button...         "); /* DS:1252 */
    getch();
    midx = 5;
    midy = 61;
    cleardevice();

    /* --- page 16: 9 lines --- */
    outtextxy(midx, midy, " Wierd but familiar blue sparks danced   "); /* DS:127C */
    midy = midy + 30;
    outtextxy(midx, midy, "around you in the chamber. In another    "); /* DS:12A6 */
    midy = midy + 30;
    outtextxy(midx, midy, "moment you would arrive. The world of    "); /* DS:12D0 */
    midy = midy + 30;
    outtextxy(midx, midy, "Dr. Dungeon's lab faded around you, as   "); /* DS:12FA */
    midy = midy + 30;
    outtextxy(midx, midy, "you vanished from the chamber. Yet even  "); /* DS:1324 */
    midy = midy + 30;
    outtextxy(midx, midy, "as you felt Eldor's ground grow firm     "); /* DS:134E */
    midy = midy + 30;
    outtextxy(midx, midy, "beneath your feet, a blinding light      "); /* DS:1378 */
    midy = midy + 30;
    outtextxy(midx, midy, "blasted your senses. Reeling, you rose to"); /* DS:13A2 */
    midy = midy + 30;
    outtextxy(midx, midy, "your feet...                             "); /* DS:13CC */
    getch();
    midx = 5;
    midy = 61;
    cleardevice();

    /* --- page 17: 10 lines --- */
    outtextxy(midx, midy, " Golden curls greeted you, as large green"); /* DS:13F6 */
    midy = midy + 30;
    outtextxy(midx, midy, "eyes beheld you. Losi was there, and     "); /* DS:1420 */
    midy = midy + 30;
    outtextxy(midx, midy, "reached forward, touching your cheek     "); /* DS:144A */
    midy = midy + 30;
    outtextxy(midx, midy, "with one silken hand. All else was silent"); /* DS:1474 */
    midy = midy + 30;
    outtextxy(midx, midy, "and echoes of a distant thunder still    "); /* DS:149E */
    midy = midy + 30;
    outtextxy(midx, midy, "resounded from the castle walls.         "); /* DS:14C8 */
    midy = midy + 30;
    outtextxy(midx, midy, " At first Losi did not speak. And there   "); /* DS:14F2 */
    midy = midy + 30;
    outtextxy(midx, midy, "were tears in her eyes. Grabbing you by  "); /* DS:151D */
    midy = midy + 30;
    outtextxy(midx, midy, "the hand, she led you toward the castle  "); /* DS:1547 */
    midy = midy + 30;
    outtextxy(midx, midy, "gate, then, stopping, she spoke...       "); /* DS:1571 */
    getch();
    midx = 5;
    midy = 61;
    cleardevice();

    closegraph();
    return 0;
}
