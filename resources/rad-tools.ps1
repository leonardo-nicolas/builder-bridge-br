# SPDX-License-Identifier: GPL-3.0-only
# Copyright (C) 2026 Builder Bridge BR contributors
#
# Builder Bridge BR / rad-tools.ps1 is free software: you can redistribute it
# and/or modify it under the terms of the GNU General Public License as
# published by the Free Software Foundation, version 3 of the License only.
# This program is distributed WITHOUT ANY WARRANTY; see --license for details.
#
# -------------------------------------------------------------------------
# UTF-8
# -------------------------------------------------------------------------

$script:Utf8NoBom = [System.Text.UTF8Encoding]::new($false)

[Console]::InputEncoding = $script:Utf8NoBom
[Console]::OutputEncoding = $script:Utf8NoBom

$global:OutputEncoding = $script:Utf8NoBom


#requires -Version 5.1

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$script:ToolName = "rad-tools.ps1"
$script:WarningLogPath = $null
$script:SuppressHumanOutput = $false
$script:JsonOutputRequested = $false

function Write-RadInfo {
    param([Parameter(Mandatory = $true)][string]$Message)
    if ($script:SuppressHumanOutput) { return }
    Write-Host "[ RAD ] $Message" -ForegroundColor Cyan
}

function Write-RadOk {
    param([Parameter(Mandatory = $true)][string]$Message)
    if ($script:SuppressHumanOutput) { return }
    Write-Host "[ O K ] $Message" -ForegroundColor Green
}

function Write-RadWarn {
    param([Parameter(Mandatory = $true)][string]$Message)
    if ($script:SuppressHumanOutput) { return }
    Write-Host "[WARN ] $Message" -ForegroundColor Yellow
}

function Write-RadError {
    param([Parameter(Mandatory = $true)][string]$Message)
    if ($script:SuppressHumanOutput) { return }
    Write-Host "[ERROR] $Message" -ForegroundColor Red
}

function Throw-RadError {
    param([Parameter(Mandatory = $true)][string]$Message)
    throw $Message
}


function Resolve-LicenseLanguage {
    param(
        [AllowEmptyString()]
        [string]$Language
    )

    if ([string]::IsNullOrWhiteSpace($Language)) {
        return "en"
    }

    switch ($Language.Trim().ToLowerInvariant()) {
        "en" { return "en" }
        "pt" { return "pt-br" }
        "br" { return "pt-br" }
        "pt-br" { return "pt-br" }

        default {
            Throw-RadError (
                "Idioma inválido para --license: '{0}'. Use en, pt ou br." -f `
                $Language
            )
        }
    }
}

function Get-LicenseTextEnglish {
    return @'
                    GNU GENERAL PUBLIC LICENSE
                       Version 3, 29 June 2007

 Copyright (C) 2007 Free Software Foundation, Inc. <https://fsf.org/>
 Everyone is permitted to copy and distribute verbatim copies
 of this license document, but changing it is not allowed.

                            Preamble

  The GNU General Public License is a free, copyleft license for
software and other kinds of works.

  The licenses for most software and other practical works are designed
to take away your freedom to share and change the works.  By contrast,
the GNU General Public License is intended to guarantee your freedom to
share and change all versions of a program--to make sure it remains free
software for all its users.  We, the Free Software Foundation, use the
GNU General Public License for most of our software; it applies also to
any other work released this way by its authors.  You can apply it to
your programs, too.

  When we speak of free software, we are referring to freedom, not
price.  Our General Public Licenses are designed to make sure that you
have the freedom to distribute copies of free software (and charge for
them if you wish), that you receive source code or can get it if you
want it, that you can change the software or use pieces of it in new
free programs, and that you know you can do these things.

  To protect your rights, we need to prevent others from denying you
these rights or asking you to surrender the rights.  Therefore, you have
certain responsibilities if you distribute copies of the software, or if
you modify it: responsibilities to respect the freedom of others.

  For example, if you distribute copies of such a program, whether
gratis or for a fee, you must pass on to the recipients the same
freedoms that you received.  You must make sure that they, too, receive
or can get the source code.  And you must show them these terms so they
know their rights.

  Developers that use the GNU GPL protect your rights with two steps:
(1) assert copyright on the software, and (2) offer you this License
giving you legal permission to copy, distribute and/or modify it.

  For the developers' and authors' protection, the GPL clearly explains
that there is no warranty for this free software.  For both users' and
authors' sake, the GPL requires that modified versions be marked as
changed, so that their problems will not be attributed erroneously to
authors of previous versions.

  Some devices are designed to deny users access to install or run
modified versions of the software inside them, although the manufacturer
can do so.  This is fundamentally incompatible with the aim of
protecting users' freedom to change the software.  The systematic
pattern of such abuse occurs in the area of products for individuals to
use, which is precisely where it is most unacceptable.  Therefore, we
have designed this version of the GPL to prohibit the practice for those
products.  If such problems arise substantially in other domains, we
stand ready to extend this provision to those domains in future versions
of the GPL, as needed to protect the freedom of users.

  Finally, every program is threatened constantly by software patents.
States should not allow patents to restrict development and use of
software on general-purpose computers, but in those that do, we wish to
avoid the special danger that patents applied to a free program could
make it effectively proprietary.  To prevent this, the GPL assures that
patents cannot be used to render the program non-free.

  The precise terms and conditions for copying, distribution and
modification follow.

                       TERMS AND CONDITIONS

  0. Definitions.

  "This License" refers to version 3 of the GNU General Public License.

  "Copyright" also means copyright-like laws that apply to other kinds of
works, such as semiconductor masks.

  "The Program" refers to any copyrightable work licensed under this
License.  Each licensee is addressed as "you".  "Licensees" and
"recipients" may be individuals or organizations.

  To "modify" a work means to copy from or adapt all or part of the work
in a fashion requiring copyright permission, other than the making of an
exact copy.  The resulting work is called a "modified version" of the
earlier work or a work "based on" the earlier work.

  A "covered work" means either the unmodified Program or a work based
on the Program.

  To "propagate" a work means to do anything with it that, without
permission, would make you directly or secondarily liable for
infringement under applicable copyright law, except executing it on a
computer or modifying a private copy.  Propagation includes copying,
distribution (with or without modification), making available to the
public, and in some countries other activities as well.

  To "convey" a work means any kind of propagation that enables other
parties to make or receive copies.  Mere interaction with a user through
a computer network, with no transfer of a copy, is not conveying.

  An interactive user interface displays "Appropriate Legal Notices"
to the extent that it includes a convenient and prominently visible
feature that (1) displays an appropriate copyright notice, and (2)
tells the user that there is no warranty for the work (except to the
extent that warranties are provided), that licensees may convey the
work under this License, and how to view a copy of this License.  If
the interface presents a list of user commands or options, such as a
menu, a prominent item in the list meets this criterion.

  1. Source Code.

  The "source code" for a work means the preferred form of the work
for making modifications to it.  "Object code" means any non-source
form of a work.

  A "Standard Interface" means an interface that either is an official
standard defined by a recognized standards body, or, in the case of
interfaces specified for a particular programming language, one that
is widely used among developers working in that language.

  The "System Libraries" of an executable work include anything, other
than the work as a whole, that (a) is included in the normal form of
packaging a Major Component, but which is not part of that Major
Component, and (b) serves only to enable use of the work with that
Major Component, or to implement a Standard Interface for which an
implementation is available to the public in source code form.  A
"Major Component", in this context, means a major essential component
(kernel, window system, and so on) of the specific operating system
(if any) on which the executable work runs, or a compiler used to
produce the work, or an object code interpreter used to run it.

  The "Corresponding Source" for a work in object code form means all
the source code needed to generate, install, and (for an executable
work) run the object code and to modify the work, including scripts to
control those activities.  However, it does not include the work's
System Libraries, or general-purpose tools or generally available free
programs which are used unmodified in performing those activities but
which are not part of the work.  For example, Corresponding Source
includes interface definition files associated with source files for
the work, and the source code for shared libraries and dynamically
linked subprograms that the work is specifically designed to require,
such as by intimate data communication or control flow between those
subprograms and other parts of the work.

  The Corresponding Source need not include anything that users
can regenerate automatically from other parts of the Corresponding
Source.

  The Corresponding Source for a work in source code form is that
same work.

  2. Basic Permissions.

  All rights granted under this License are granted for the term of
copyright on the Program, and are irrevocable provided the stated
conditions are met.  This License explicitly affirms your unlimited
permission to run the unmodified Program.  The output from running a
covered work is covered by this License only if the output, given its
content, constitutes a covered work.  This License acknowledges your
rights of fair use or other equivalent, as provided by copyright law.

  You may make, run and propagate covered works that you do not
convey, without conditions so long as your license otherwise remains
in force.  You may convey covered works to others for the sole purpose
of having them make modifications exclusively for you, or provide you
with facilities for running those works, provided that you comply with
the terms of this License in conveying all material for which you do
not control copyright.  Those thus making or running the covered works
for you must do so exclusively on your behalf, under your direction
and control, on terms that prohibit them from making any copies of
your copyrighted material outside their relationship with you.

  Conveying under any other circumstances is permitted solely under
the conditions stated below.  Sublicensing is not allowed; section 10
makes it unnecessary.

  3. Protecting Users' Legal Rights From Anti-Circumvention Law.

  No covered work shall be deemed part of an effective technological
measure under any applicable law fulfilling obligations under article
11 of the WIPO copyright treaty adopted on 20 December 1996, or
similar laws prohibiting or restricting circumvention of such
measures.

  When you convey a covered work, you waive any legal power to forbid
circumvention of technological measures to the extent such circumvention
is effected by exercising rights under this License with respect to
the covered work, and you disclaim any intention to limit operation or
modification of the work as a means of enforcing, against the work's
users, your or third parties' legal rights to forbid circumvention of
technological measures.

  4. Conveying Verbatim Copies.

  You may convey verbatim copies of the Program's source code as you
receive it, in any medium, provided that you conspicuously and
appropriately publish on each copy an appropriate copyright notice;
keep intact all notices stating that this License and any
non-permissive terms added in accord with section 7 apply to the code;
keep intact all notices of the absence of any warranty; and give all
recipients a copy of this License along with the Program.

  You may charge any price or no price for each copy that you convey,
and you may offer support or warranty protection for a fee.

  5. Conveying Modified Source Versions.

  You may convey a work based on the Program, or the modifications to
produce it from the Program, in the form of source code under the
terms of section 4, provided that you also meet all of these conditions:

    a) The work must carry prominent notices stating that you modified
    it, and giving a relevant date.

    b) The work must carry prominent notices stating that it is
    released under this License and any conditions added under section
    7.  This requirement modifies the requirement in section 4 to
    "keep intact all notices".

    c) You must license the entire work, as a whole, under this
    License to anyone who comes into possession of a copy.  This
    License will therefore apply, along with any applicable section 7
    additional terms, to the whole of the work, and all its parts,
    regardless of how they are packaged.  This License gives no
    permission to license the work in any other way, but it does not
    invalidate such permission if you have separately received it.

    d) If the work has interactive user interfaces, each must display
    Appropriate Legal Notices; however, if the Program has interactive
    interfaces that do not display Appropriate Legal Notices, your
    work need not make them do so.

  A compilation of a covered work with other separate and independent
works, which are not by their nature extensions of the covered work,
and which are not combined with it such as to form a larger program,
in or on a volume of a storage or distribution medium, is called an
"aggregate" if the compilation and its resulting copyright are not
used to limit the access or legal rights of the compilation's users
beyond what the individual works permit.  Inclusion of a covered work
in an aggregate does not cause this License to apply to the other
parts of the aggregate.

  6. Conveying Non-Source Forms.

  You may convey a covered work in object code form under the terms
of sections 4 and 5, provided that you also convey the
machine-readable Corresponding Source under the terms of this License,
in one of these ways:

    a) Convey the object code in, or embodied in, a physical product
    (including a physical distribution medium), accompanied by the
    Corresponding Source fixed on a durable physical medium
    customarily used for software interchange.

    b) Convey the object code in, or embodied in, a physical product
    (including a physical distribution medium), accompanied by a
    written offer, valid for at least three years and valid for as
    long as you offer spare parts or customer support for that product
    model, to give anyone who possesses the object code either (1) a
    copy of the Corresponding Source for all the software in the
    product that is covered by this License, on a durable physical
    medium customarily used for software interchange, for a price no
    more than your reasonable cost of physically performing this
    conveying of source, or (2) access to copy the
    Corresponding Source from a network server at no charge.

    c) Convey individual copies of the object code with a copy of the
    written offer to provide the Corresponding Source.  This
    alternative is allowed only occasionally and noncommercially, and
    only if you received the object code with such an offer, in accord
    with subsection 6b.

    d) Convey the object code by offering access from a designated
    place (gratis or for a charge), and offer equivalent access to the
    Corresponding Source in the same way through the same place at no
    further charge.  You need not require recipients to copy the
    Corresponding Source along with the object code.  If the place to
    copy the object code is a network server, the Corresponding Source
    may be on a different server (operated by you or a third party)
    that supports equivalent copying facilities, provided you maintain
    clear directions next to the object code saying where to find the
    Corresponding Source.  Regardless of what server hosts the
    Corresponding Source, you remain obligated to ensure that it is
    available for as long as needed to satisfy these requirements.

    e) Convey the object code using peer-to-peer transmission, provided
    you inform other peers where the object code and Corresponding
    Source of the work are being offered to the general public at no
    charge under subsection 6d.

  A separable portion of the object code, whose source code is excluded
from the Corresponding Source as a System Library, need not be
included in conveying the object code work.

  A "User Product" is either (1) a "consumer product", which means any
tangible personal property which is normally used for personal, family,
or household purposes, or (2) anything designed or sold for incorporation
into a dwelling.  In determining whether a product is a consumer product,
doubtful cases shall be resolved in favor of coverage.  For a particular
product received by a particular user, "normally used" refers to a
typical or common use of that class of product, regardless of the status
of the particular user or of the way in which the particular user
actually uses, or expects or is expected to use, the product.  A product
is a consumer product regardless of whether the product has substantial
commercial, industrial or non-consumer uses, unless such uses represent
the only significant mode of use of the product.

  "Installation Information" for a User Product means any methods,
procedures, authorization keys, or other information required to install
and execute modified versions of a covered work in that User Product from
a modified version of its Corresponding Source.  The information must
suffice to ensure that the continued functioning of the modified object
code is in no case prevented or interfered with solely because
modification has been made.

  If you convey an object code work under this section in, or with, or
specifically for use in, a User Product, and the conveying occurs as
part of a transaction in which the right of possession and use of the
User Product is transferred to the recipient in perpetuity or for a
fixed term (regardless of how the transaction is characterized), the
Corresponding Source conveyed under this section must be accompanied
by the Installation Information.  But this requirement does not apply
if neither you nor any third party retains the ability to install
modified object code on the User Product (for example, the work has
been installed in ROM).

  The requirement to provide Installation Information does not include a
requirement to continue to provide support service, warranty, or updates
for a work that has been modified or installed by the recipient, or for
the User Product in which it has been modified or installed.  Access to a
network may be denied when the modification itself materially and
adversely affects the operation of the network or violates the rules and
protocols for communication across the network.

  Corresponding Source conveyed, and Installation Information provided,
in accord with this section must be in a format that is publicly
documented (and with an implementation available to the public in
source code form), and must require no special password or key for
unpacking, reading or copying.

  7. Additional Terms.

  "Additional permissions" are terms that supplement the terms of this
License by making exceptions from one or more of its conditions.
Additional permissions that are applicable to the entire Program shall
be treated as though they were included in this License, to the extent
that they are valid under applicable law.  If additional permissions
apply only to part of the Program, that part may be used separately
under those permissions, but the entire Program remains governed by
this License without regard to the additional permissions.

  When you convey a copy of a covered work, you may at your option
remove any additional permissions from that copy, or from any part of
it.  (Additional permissions may be written to require their own
removal in certain cases when you modify the work.)  You may place
additional permissions on material, added by you to a covered work,
for which you have or can give appropriate copyright permission.

  Notwithstanding any other provision of this License, for material you
add to a covered work, you may (if authorized by the copyright holders of
that material) supplement the terms of this License with terms:

    a) Disclaiming warranty or limiting liability differently from the
    terms of sections 15 and 16 of this License; or

    b) Requiring preservation of specified reasonable legal notices or
    author attributions in that material or in the Appropriate Legal
    Notices displayed by works containing it; or

    c) Prohibiting misrepresentation of the origin of that material, or
    requiring that modified versions of such material be marked in
    reasonable ways as different from the original version; or

    d) Limiting the use for publicity purposes of names of licensors or
    authors of the material; or

    e) Declining to grant rights under trademark law for use of some
    trade names, trademarks, or service marks; or

    f) Requiring indemnification of licensors and authors of that
    material by anyone who conveys the material (or modified versions of
    it) with contractual assumptions of liability to the recipient, for
    any liability that these contractual assumptions directly impose on
    those licensors and authors.

  All other non-permissive additional terms are considered "further
restrictions" within the meaning of section 10.  If the Program as you
received it, or any part of it, contains a notice stating that it is
governed by this License along with a term that is a further
restriction, you may remove that term.  If a license document contains
a further restriction but permits relicensing or conveying under this
License, you may add to a covered work material governed by the terms
of that license document, provided that the further restriction does
not survive such relicensing or conveying.

  If you add terms to a covered work in accord with this section, you
must place, in the relevant source files, a statement of the
additional terms that apply to those files, or a notice indicating
where to find the applicable terms.

  Additional terms, permissive or non-permissive, may be stated in the
form of a separately written license, or stated as exceptions;
the above requirements apply either way.

  8. Termination.

  You may not propagate or modify a covered work except as expressly
provided under this License.  Any attempt otherwise to propagate or
modify it is void, and will automatically terminate your rights under
this License (including any patent licenses granted under the third
paragraph of section 11).

  However, if you cease all violation of this License, then your
license from a particular copyright holder is reinstated (a)
provisionally, unless and until the copyright holder explicitly and
finally terminates your license, and (b) permanently, if the copyright
holder fails to notify you of the violation by some reasonable means
prior to 60 days after the cessation.

  Moreover, your license from a particular copyright holder is
reinstated permanently if the copyright holder notifies you of the
violation by some reasonable means, this is the first time you have
received notice of violation of this License (for any work) from that
copyright holder, and you cure the violation prior to 30 days after
your receipt of the notice.

  Termination of your rights under this section does not terminate the
licenses of parties who have received copies or rights from you under
this License.  If your rights have been terminated and not permanently
reinstated, you do not qualify to receive new licenses for the same
material under section 10.

  9. Acceptance Not Required for Having Copies.

  You are not required to accept this License in order to receive or
run a copy of the Program.  Ancillary propagation of a covered work
occurring solely as a consequence of using peer-to-peer transmission
to receive a copy likewise does not require acceptance.  However,
nothing other than this License grants you permission to propagate or
modify any covered work.  These actions infringe copyright if you do
not accept this License.  Therefore, by modifying or propagating a
covered work, you indicate your acceptance of this License to do so.

  10. Automatic Licensing of Downstream Recipients.

  Each time you convey a covered work, the recipient automatically
receives a license from the original licensors, to run, modify and
propagate that work, subject to this License.  You are not responsible
for enforcing compliance by third parties with this License.

  An "entity transaction" is a transaction transferring control of an
organization, or substantially all assets of one, or subdividing an
organization, or merging organizations.  If propagation of a covered
work results from an entity transaction, each party to that
transaction who receives a copy of the work also receives whatever
licenses to the work the party's predecessor in interest had or could
give under the previous paragraph, plus a right to possession of the
Corresponding Source of the work from the predecessor in interest, if
the predecessor has it or can get it with reasonable efforts.

  You may not impose any further restrictions on the exercise of the
rights granted or affirmed under this License.  For example, you may
not impose a license fee, royalty, or other charge for exercise of
rights granted under this License, and you may not initiate litigation
(including a cross-claim or counterclaim in a lawsuit) alleging that
any patent claim is infringed by making, using, selling, offering for
sale, or importing the Program or any portion of it.

  11. Patents.

  A "contributor" is a copyright holder who authorizes use under this
License of the Program or a work on which the Program is based.  The
work thus licensed is called the contributor's "contributor version".

  A contributor's "essential patent claims" are all patent claims
owned or controlled by the contributor, whether already acquired or
hereafter acquired, that would be infringed by some manner, permitted
by this License, of making, using, or selling its contributor version,
but do not include claims that would be infringed only as a
consequence of further modification of the contributor version.  For
purposes of this definition, "control" includes the right to grant
patent sublicenses in a manner consistent with the requirements of
this License.

  Each contributor grants you a non-exclusive, worldwide, royalty-free
patent license under the contributor's essential patent claims, to
make, use, sell, offer for sale, import and otherwise run, modify and
propagate the contents of its contributor version.

  In the following three paragraphs, a "patent license" is any express
agreement or commitment, however denominated, not to enforce a patent
(such as an express permission to practice a patent or covenant not to
sue for patent infringement).  To "grant" such a patent license to a
party means to make such an agreement or commitment not to enforce a
patent against the party.

  If you convey a covered work, knowingly relying on a patent license,
and the Corresponding Source of the work is not available for anyone
to copy, free of charge and under the terms of this License, through a
publicly available network server or other readily accessible means,
then you must either (1) cause the Corresponding Source to be so
available, or (2) arrange to deprive yourself of the benefit of the
patent license for this particular work, or (3) arrange, in a manner
consistent with the requirements of this License, to extend the patent
license to downstream recipients.  "Knowingly relying" means you have
actual knowledge that, but for the patent license, your conveying the
covered work in a country, or your recipient's use of the covered work
in a country, would infringe one or more identifiable patents in that
country that you have reason to believe are valid.

  If, pursuant to or in connection with a single transaction or
arrangement, you convey, or propagate by procuring conveyance of, a
covered work, and grant a patent license to some of the parties
receiving the covered work authorizing them to use, propagate, modify
or convey a specific copy of the covered work, then the patent license
you grant is automatically extended to all recipients of the covered
work and works based on it.

  A patent license is "discriminatory" if it does not include within
the scope of its coverage, prohibits the exercise of, or is
conditioned on the non-exercise of one or more of the rights that are
specifically granted under this License.  You may not convey a covered
work if you are a party to an arrangement with a third party that is
in the business of distributing software, under which you make payment
to the third party based on the extent of your activity of conveying
the work, and under which the third party grants, to any of the
parties who would receive the covered work from you, a discriminatory
patent license (a) in connection with copies of the covered work
conveyed by you (or copies made from those copies), or (b) primarily
for and in connection with specific products or compilations that
contain the covered work, unless you entered into that arrangement,
or that patent license was granted, prior to 28 March 2007.

  Nothing in this License shall be construed as excluding or limiting
any implied license or other defenses to infringement that may
otherwise be available to you under applicable patent law.

  12. No Surrender of Others' Freedom.

  If conditions are imposed on you (whether by court order, agreement or
otherwise) that contradict the conditions of this License, they do not
excuse you from the conditions of this License.  If you cannot convey a
covered work so as to satisfy simultaneously your obligations under this
License and any other pertinent obligations, then as a consequence you may
not convey it at all.  For example, if you agree to terms that obligate you
to collect a royalty for further conveying from those to whom you convey
the Program, the only way you could satisfy both those terms and this
License would be to refrain entirely from conveying the Program.

  13. Use with the GNU Affero General Public License.

  Notwithstanding any other provision of this License, you have
permission to link or combine any covered work with a work licensed
under version 3 of the GNU Affero General Public License into a single
combined work, and to convey the resulting work.  The terms of this
License will continue to apply to the part which is the covered work,
but the special requirements of the GNU Affero General Public License,
section 13, concerning interaction through a network will apply to the
combination as such.

  14. Revised Versions of this License.

  The Free Software Foundation may publish revised and/or new versions of
the GNU General Public License from time to time.  Such new versions will
be similar in spirit to the present version, but may differ in detail to
address new problems or concerns.

  Each version is given a distinguishing version number.  If the
Program specifies that a certain numbered version of the GNU General
Public License "or any later version" applies to it, you have the
option of following the terms and conditions either of that numbered
version or of any later version published by the Free Software
Foundation.  If the Program does not specify a version number of the
GNU General Public License, you may choose any version ever published
by the Free Software Foundation.

  If the Program specifies that a proxy can decide which future
versions of the GNU General Public License can be used, that proxy's
public statement of acceptance of a version permanently authorizes you
to choose that version for the Program.

  Later license versions may give you additional or different
permissions.  However, no additional obligations are imposed on any
author or copyright holder as a result of your choosing to follow a
later version.

  15. Disclaimer of Warranty.

  THERE IS NO WARRANTY FOR THE PROGRAM, TO THE EXTENT PERMITTED BY
APPLICABLE LAW.  EXCEPT WHEN OTHERWISE STATED IN WRITING THE COPYRIGHT
HOLDERS AND/OR OTHER PARTIES PROVIDE THE PROGRAM "AS IS" WITHOUT WARRANTY
OF ANY KIND, EITHER EXPRESSED OR IMPLIED, INCLUDING, BUT NOT LIMITED TO,
THE IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR
PURPOSE.  THE ENTIRE RISK AS TO THE QUALITY AND PERFORMANCE OF THE PROGRAM
IS WITH YOU.  SHOULD THE PROGRAM PROVE DEFECTIVE, YOU ASSUME THE COST OF
ALL NECESSARY SERVICING, REPAIR OR CORRECTION.

  16. Limitation of Liability.

  IN NO EVENT UNLESS REQUIRED BY APPLICABLE LAW OR AGREED TO IN WRITING
WILL ANY COPYRIGHT HOLDER, OR ANY OTHER PARTY WHO MODIFIES AND/OR CONVEYS
THE PROGRAM AS PERMITTED ABOVE, BE LIABLE TO YOU FOR DAMAGES, INCLUDING ANY
GENERAL, SPECIAL, INCIDENTAL OR CONSEQUENTIAL DAMAGES ARISING OUT OF THE
USE OR INABILITY TO USE THE PROGRAM (INCLUDING BUT NOT LIMITED TO LOSS OF
DATA OR DATA BEING RENDERED INACCURATE OR LOSSES SUSTAINED BY YOU OR THIRD
PARTIES OR A FAILURE OF THE PROGRAM TO OPERATE WITH ANY OTHER PROGRAMS),
EVEN IF SUCH HOLDER OR OTHER PARTY HAS BEEN ADVISED OF THE POSSIBILITY OF
SUCH DAMAGES.

  17. Interpretation of Sections 15 and 16.

  If the disclaimer of warranty and limitation of liability provided
above cannot be given local legal effect according to their terms,
reviewing courts shall apply local law that most closely approximates
an absolute waiver of all civil liability in connection with the
Program, unless a warranty or assumption of liability accompanies a
copy of the Program in return for a fee.

                     END OF TERMS AND CONDITIONS

            How to Apply These Terms to Your New Programs

  If you develop a new program, and you want it to be of the greatest
possible use to the public, the best way to achieve this is to make it
free software which everyone can redistribute and change under these terms.

  To do so, attach the following notices to the program.  It is safest
to attach them to the start of each source file to most effectively
state the exclusion of warranty; and each file should have at least
the "copyright" line and a pointer to where the full notice is found.

    <one line to give the program's name and a brief idea of what it does.>
    Copyright (C) <year>  <name of author>

    This program is free software: you can redistribute it and/or modify
    it under the terms of the GNU General Public License as published by
    the Free Software Foundation, either version 3 of the License, or
    (at your option) any later version.

    This program is distributed in the hope that it will be useful,
    but WITHOUT ANY WARRANTY; without even the implied warranty of
    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
    GNU General Public License for more details.

    You should have received a copy of the GNU General Public License
    along with this program.  If not, see <https://www.gnu.org/licenses/>.

Also add information on how to contact you by electronic and paper mail.

  If the program does terminal interaction, make it output a short
notice like this when it starts in an interactive mode:

    <program>  Copyright (C) <year>  <name of author>
    This program comes with ABSOLUTELY NO WARRANTY; for details type `show w'.
    This is free software, and you are welcome to redistribute it
    under certain conditions; type `show c' for details.

The hypothetical commands `show w' and `show c' should show the appropriate
parts of the General Public License.  Of course, your program's commands
might be different; for a GUI interface, you would use an "about box".

  You should also get your employer (if you work as a programmer) or school,
if any, to sign a "copyright disclaimer" for the program, if necessary.
For more information on this, and how to apply and follow the GNU GPL, see
<https://www.gnu.org/licenses/>.

  The GNU General Public License does not permit incorporating your program
into proprietary programs.  If your program is a subroutine library, you
may consider it more useful to permit linking proprietary applications with
the library.  If this is what you want to do, use the GNU Lesser General
Public License instead of this License.  But first, please read
<https://www.gnu.org/licenses/why-not-lgpl.html>.

================================================================================
 BUILDER BRIDGE BR — PROJECT / THIRD-PARTY NOTICE
================================================================================

Project licensing
-----------------
Builder Bridge BR and rad-tools.ps1 are distributed under GNU GPL version 3
ONLY (SPDX-License-Identifier: GPL-3.0-only). The GPL text above is the
governing license.

The choice of GPL-3.0-only is intended to keep distributed covered versions
and covered derivative works free under the GPL's copyleft conditions. It does
not mean that purely private/internal modifications must always be published;
source-disclosure duties depend on the conveyance/distribution rules in GPLv3.

Patents
-------
GPLv3 section 11 contains an express patent license from contributors for the
essential patent claims described there. GPLv3 does not create, register, or
guarantee a patent.

Brazilian-law context (informational only)
------------------------------------------
Brazilian Law No. 9,609/1998, article 2, provides specific copyright-style
protection for computer programs and section 2(3) states that protection does
not depend on registration. Brazilian Law No. 9,610/1998, article 7(XII), also
lists computer programs among protected intellectual works, subject to the
specific software statute. Brazilian Law No. 9,279/1996, article 10(V), states
that computer programs 'as such' are not considered inventions or utility
models. These references do not constitute legal advice.

Official Brazilian sources:
  https://www.planalto.gov.br/ccivil_03/leis/l9609.htm
  https://www.planalto.gov.br/ccivil_03/leis/l9610.htm
  https://www.planalto.gov.br/ccivil_03/leis/l9279.htm

Third-party software and trademarks
------------------------------------
This project's GPL does not relicense third-party software merely because
Builder Bridge BR discovers, invokes, or interoperates with it. RAD Studio,
C++Builder, Delphi, Embarcadero/Idera toolchains, Microsoft products, SDKs,
component libraries, debuggers, runtimes and other third-party materials
remain subject to their own licenses/EULAs. Builder Bridge BR is independent
and unofficial and does not distribute proprietary RAD Studio toolchain
components as GPL code.

Embarcadero/Idera legal portal:
  https://www.ideracorp.com/legal/embarcadero

User projects
-------------
Reading, editing, building or generating metadata for a user's .cbproj,
.groupproj, C++, Delphi or other project files does not automatically
relicense the user's project under GPL.

NO LEGAL ADVICE
---------------
This notice is informational and does not replace professional legal advice.
================================================================================

'@
}

function Get-LicenseTextPortugueseBrazil {
    return @'
> This is an unofficial translation of the GNU General Public License into Brazilian Portuguese. It was not published by the Free Software Foundation, and does not legally state the distribution terms for software that uses the GNU GPL—only the original English text of the GNU GPL does that. However, we hope that this translation will help Brazilian Portuguese speakers understand the GNU GPL better.
>
> Esta é uma tradução não oficial da GNU General Public License para o português brasileiro. Ela não foi publicada pela Free Software Foundation e não estabelece juridicamente os termos de distribuição do software que utiliza a GNU GPL — somente o texto original em inglês da GNU GPL tem esse efeito. Esperamos, contudo, que esta tradução ajude falantes de português brasileiro a compreender melhor a GNU GPL.
>
> You may publish this translation, modified or unmodified, only under the terms at https://www.gnu.org/licenses/translations.html
>
> Você pode publicar esta tradução, modificada ou não, somente nos termos descritos em https://www.gnu.org/licenses/translations.html

# LICENÇA PÚBLICA GERAL GNU

Versão 3, 29 de junho de 2007

Copyright © 2007 Free Software Foundation, Inc. <https://fsf.org/>

É permitido a qualquer pessoa copiar e distribuir cópias literais deste documento de licença, mas não é permitido alterá-lo.

## Preâmbulo

A Licença Pública Geral GNU é uma licença livre, com copyleft, destinada a software e a outros tipos de obras.

As licenças da maioria dos softwares e de outras obras práticas são concebidas para retirar sua liberdade de compartilhar e modificar essas obras. Em contraste, a Licença Pública Geral GNU foi concebida para garantir sua liberdade de compartilhar e modificar todas as versões de um programa — assegurando que ele permaneça software livre para todos os seus usuários. Nós, da Free Software Foundation, utilizamos a GNU GPL na maior parte dos nossos softwares; ela também se aplica a qualquer outra obra lançada dessa forma por seus autores. Você também pode aplicá-la aos seus programas.

Quando falamos em software livre, estamos falando de liberdade, não de preço. Nossas Licenças Públicas Gerais são concebidas para assegurar que você tenha liberdade para distribuir cópias de software livre — cobrando por elas, se desejar —, que receba o código-fonte ou possa obtê-lo, que possa modificar o software ou utilizar partes dele em novos programas livres e que saiba que possui essas liberdades.

Para proteger seus direitos, precisamos impedir que outras pessoas neguem esses direitos a você ou peçam que você os renuncie. Por isso, se você distribuir cópias do software ou modificá-lo, terá determinadas responsabilidades: responsabilidades de respeitar a liberdade das outras pessoas.

Por exemplo, se você distribuir cópias de um programa dessa natureza, gratuitamente ou mediante cobrança, deverá transmitir aos destinatários as mesmas liberdades que recebeu. Você deverá assegurar que eles também recebam ou possam obter o código-fonte. E deverá apresentar-lhes estes termos para que conheçam seus direitos.

Os desenvolvedores que utilizam a GNU GPL protegem seus direitos em duas etapas: (1) afirmam seus direitos autorais sobre o software; e (2) oferecem a você esta Licença, concedendo permissão jurídica para copiá-lo, distribuí-lo e/ou modificá-lo.

Para proteger desenvolvedores e autores, a GPL deixa claro que não há garantia para este software livre. Em benefício tanto dos usuários quanto dos autores, a GPL exige que versões modificadas sejam identificadas como modificadas, para que eventuais problemas nelas existentes não sejam atribuídos incorretamente aos autores de versões anteriores.

Alguns dispositivos são projetados para negar aos usuários o acesso necessário para instalar ou executar versões modificadas do software neles, embora o fabricante consiga fazê-lo. Isso é fundamentalmente incompatível com o objetivo de proteger a liberdade dos usuários de modificar o software. Esse padrão sistemático de abuso ocorre na área de produtos destinados ao uso individual, justamente onde ele é mais inaceitável. Por isso, elaboramos esta versão da GPL para proibir essa prática nesses produtos. Se problemas dessa natureza surgirem de modo substancial em outros domínios, estaremos preparados para estender essa disposição a esses domínios em futuras versões da GPL, conforme necessário para proteger a liberdade dos usuários.

Por fim, todos os programas estão constantemente ameaçados por patentes de software. Os Estados não deveriam permitir que patentes restringissem o desenvolvimento e o uso de software em computadores de uso geral; porém, nos lugares onde isso acontece, desejamos evitar o risco específico de que patentes aplicadas a um programa livre possam torná-lo efetivamente proprietário. Para impedir isso, a GPL procura assegurar que patentes não possam ser utilizadas para tornar o programa não livre.

Os termos e condições precisos para cópia, distribuição e modificação seguem abaixo.

## TERMOS E CONDIÇÕES

### 0. Definições

“Esta Licença” refere-se à versão 3 da GNU General Public License.

“Copyright” ou “direitos autorais” também abrangem leis semelhantes a direitos autorais que se apliquem a outros tipos de obras, como máscaras de semicondutores.

“O Programa” refere-se a qualquer obra protegida por direitos autorais licenciada sob esta Licença. Cada licenciado é tratado como “você”. “Licenciados” e “destinatários” podem ser pessoas físicas ou organizações.

“Modificar” uma obra significa copiar ou adaptar toda ou parte dela de forma que, para fazê-lo, seja necessária autorização do titular dos direitos autorais, exceto pela produção de uma cópia exata. A obra resultante é chamada de “versão modificada” da obra anterior ou de obra “baseada em” a obra anterior.

Uma “obra abrangida” significa o Programa não modificado ou uma obra baseada no Programa.

“Propagar” uma obra significa fazer com ela qualquer coisa que, sem autorização, tornaria você direta ou indiretamente responsável por violação da legislação de direitos autorais aplicável, exceto executá-la em um computador ou modificar uma cópia privada. A propagação inclui copiar, distribuir — com ou sem modificação —, disponibilizar ao público e, em alguns países, outras atividades.

“Transmitir” uma obra significa qualquer forma de propagação que permita a outras partes produzir ou receber cópias. A mera interação com um usuário por meio de uma rede de computadores, sem transferência de uma cópia, não constitui transmissão.

Uma interface interativa de usuário apresenta “Avisos Legais Apropriados” quando inclui um recurso conveniente e claramente visível que (1) mostra um aviso de direitos autorais apropriado e (2) informa ao usuário que não há garantia para a obra — exceto na medida em que garantias sejam fornecidas —, que os licenciados podem transmitir a obra sob esta Licença e como consultar uma cópia desta Licença. Se a interface apresentar uma lista de comandos ou opções ao usuário, como um menu, um item claramente visível nessa lista satisfaz esse critério.

### 1. Código-fonte

O “código-fonte” de uma obra significa a forma preferencial da obra para realizar modificações nela. “Código-objeto” significa qualquer forma de uma obra que não seja código-fonte.

Uma “Interface Padrão” significa uma interface que seja um padrão oficial definido por uma entidade de padronização reconhecida ou, no caso de interfaces especificadas para uma linguagem de programação específica, uma interface amplamente utilizada entre desenvolvedores que trabalham nessa linguagem.

As “Bibliotecas de Sistema” de uma obra executável incluem qualquer elemento, além da obra como um todo, que (a) esteja incluído na forma normal de empacotamento de um Componente Principal, mas não faça parte desse Componente Principal; e (b) sirva apenas para permitir o uso da obra com esse Componente Principal ou para implementar uma Interface Padrão cuja implementação esteja disponível ao público em forma de código-fonte. Um “Componente Principal”, neste contexto, significa um componente essencial do sistema operacional específico — como kernel, sistema de janelas e semelhantes — no qual a obra executável é executada, ou um compilador usado para produzir a obra, ou um interpretador de código-objeto usado para executá-la.

O “Fonte Correspondente” de uma obra em forma de código-objeto significa todo o código-fonte necessário para gerar, instalar e — no caso de uma obra executável — executar o código-objeto e modificar a obra, incluindo scripts usados para controlar essas atividades. Contudo, ele não inclui as Bibliotecas de Sistema da obra, nem ferramentas de uso geral ou programas livres geralmente disponíveis que sejam utilizados sem modificação na realização dessas atividades e que não façam parte da obra. Por exemplo, o Fonte Correspondente inclui arquivos de definição de interface associados aos arquivos-fonte da obra e o código-fonte de bibliotecas compartilhadas e subprogramas vinculados dinamicamente que a obra tenha sido especificamente projetada para exigir, como ocorre por comunicação íntima de dados ou fluxo de controle entre esses subprogramas e outras partes da obra.

O Fonte Correspondente não precisa incluir nada que os usuários possam regenerar automaticamente a partir de outras partes do Fonte Correspondente.

O Fonte Correspondente de uma obra em forma de código-fonte é a própria obra.

### 2. Permissões básicas

Todos os direitos concedidos sob esta Licença são concedidos durante o prazo de proteção dos direitos autorais do Programa e são irrevogáveis desde que as condições estabelecidas sejam cumpridas. Esta Licença afirma expressamente sua permissão ilimitada para executar o Programa não modificado. A saída da execução de uma obra abrangida só é abrangida por esta Licença se, considerando seu conteúdo, constituir uma obra abrangida. Esta Licença reconhece seus direitos de uso justo ou equivalentes, conforme previstos pela legislação de direitos autorais.

Você pode criar, executar e propagar obras abrangidas que não transmitir, sem condições, desde que sua licença permaneça em vigor. Você pode transmitir obras abrangidas a terceiros com o único propósito de fazer com que realizem modificações exclusivamente para você ou lhe forneçam instalações para executar essas obras, desde que cumpra os termos desta Licença ao transmitir todo material sobre o qual você não controla os direitos autorais. As pessoas que produzirem ou executarem as obras abrangidas para você deverão fazê-lo exclusivamente em seu nome, sob sua direção e controle e segundo termos que as proíbam de produzir cópias do seu material protegido por direitos autorais fora da relação que mantêm com você.

A transmissão em quaisquer outras circunstâncias só é permitida segundo as condições estabelecidas abaixo. Não é permitido sublicenciamento; a seção 10 o torna desnecessário.

### 3. Proteção dos direitos legais dos usuários contra leis antielisão

Nenhuma obra abrangida será considerada parte de uma medida tecnológica eficaz nos termos de qualquer lei aplicável que cumpra obrigações previstas no artigo 11 do Tratado da OMPI sobre Direito de Autor, adotado em 20 de dezembro de 1996, ou de leis semelhantes que proíbam ou restrinjam a elisão dessas medidas.

Quando você transmite uma obra abrangida, renuncia a qualquer poder jurídico de proibir a elisão de medidas tecnológicas na medida em que essa elisão seja realizada mediante o exercício de direitos concedidos por esta Licença em relação à obra abrangida; e renuncia a qualquer intenção de limitar a operação ou modificação da obra como forma de impor, contra os usuários da obra, direitos jurídicos seus ou de terceiros destinados a proibir a elisão de medidas tecnológicas.

### 4. Transmissão de cópias literais

Você pode transmitir cópias literais do código-fonte do Programa tal como o recebeu, em qualquer meio, desde que publique de forma clara e apropriada em cada cópia um aviso de direitos autorais adequado; mantenha intactos todos os avisos que indiquem que esta Licença e quaisquer termos não permissivos adicionados de acordo com a seção 7 se aplicam ao código; mantenha intactos todos os avisos relativos à ausência de garantia; e forneça a todos os destinatários uma cópia desta Licença juntamente com o Programa.

Você pode cobrar qualquer preço, inclusive preço algum, por cada cópia que transmitir e pode oferecer, mediante pagamento, suporte ou proteção por garantia.

### 5. Transmissão de versões-fonte modificadas

Você pode transmitir uma obra baseada no Programa, ou as modificações necessárias para produzi-la a partir do Programa, na forma de código-fonte, segundo os termos da seção 4, desde que também cumpra todas as condições seguintes:

* a) A obra deve conter avisos claros afirmando que você a modificou e informando uma data relevante.
* b) A obra deve conter avisos claros afirmando que é lançada sob esta Licença e sob quaisquer condições adicionadas nos termos da seção 7. Esse requisito modifica o requisito da seção 4 de manter intactos todos os avisos.
* c) Você deverá licenciar a obra, como um todo, sob esta Licença, a qualquer pessoa que venha a possuir uma cópia. Consequentemente, esta Licença será aplicável, juntamente com quaisquer termos adicionais pertinentes da seção 7, à obra inteira e a todas as suas partes, independentemente de como sejam empacotadas. Esta Licença não concede permissão para licenciar a obra de outra forma, mas não invalida uma permissão dessa natureza que você tenha recebido separadamente.
* d) Se a obra tiver interfaces interativas de usuário, cada uma deverá apresentar Avisos Legais Apropriados; porém, se o Programa tiver interfaces interativas que não apresentem Avisos Legais Apropriados, sua obra não precisa fazê-lo.

Uma compilação de uma obra abrangida com outras obras separadas e independentes, que não sejam por sua natureza extensões da obra abrangida e que não estejam combinadas com ela de modo a formar um programa maior, em um volume de armazenamento ou meio de distribuição, é chamada de “agregado” quando a compilação e os direitos autorais decorrentes dela não forem utilizados para limitar o acesso ou os direitos legais dos usuários da compilação além do permitido pelas obras individuais. A inclusão de uma obra abrangida em um agregado não faz com que esta Licença se aplique às demais partes do agregado.

### 6. Transmissão em formas que não sejam código-fonte

Você pode transmitir uma obra abrangida em forma de código-objeto segundo os termos das seções 4 e 5, desde que também transmita o Fonte Correspondente, em formato legível por máquina, nos termos desta Licença, por uma das seguintes formas:

* a) Transmitir o código-objeto em um produto físico — ou incorporado a ele, incluindo meio físico de distribuição — acompanhado do Fonte Correspondente fixado em meio físico durável habitualmente utilizado para intercâmbio de software.
* b) Transmitir o código-objeto em um produto físico — ou incorporado a ele, incluindo meio físico de distribuição — acompanhado de uma oferta escrita, válida por pelo menos três anos e válida enquanto você oferecer peças sobressalentes ou suporte ao cliente para aquele modelo de produto, para fornecer a qualquer pessoa que possua o código-objeto: (1) uma cópia do Fonte Correspondente de todo o software do produto abrangido por esta Licença, em meio físico durável habitualmente utilizado para intercâmbio de software, por preço não superior ao custo razoável de realizar fisicamente essa transmissão do fonte; ou (2) acesso para copiar o Fonte Correspondente de um servidor de rede, sem cobrança.
* c) Transmitir cópias individuais do código-objeto acompanhadas de uma cópia da oferta escrita para fornecer o Fonte Correspondente. Essa alternativa é permitida apenas ocasionalmente e sem fins comerciais, e somente se você tiver recebido o código-objeto acompanhado dessa oferta, de acordo com a subseção 6b.
* d) Transmitir o código-objeto oferecendo acesso a ele a partir de um local designado — gratuitamente ou mediante cobrança — e oferecer acesso equivalente ao Fonte Correspondente, da mesma forma e no mesmo local, sem custo adicional. Você não precisa exigir que os destinatários copiem o Fonte Correspondente juntamente com o código-objeto. Se o local para copiar o código-objeto for um servidor de rede, o Fonte Correspondente poderá estar em outro servidor — operado por você ou por um terceiro — que ofereça meios equivalentes de cópia, desde que você mantenha instruções claras ao lado do código-objeto informando onde encontrar o Fonte Correspondente. Independentemente de qual servidor hospede o Fonte Correspondente, você continua obrigado a assegurar que ele permaneça disponível pelo tempo necessário para cumprir esses requisitos.
* e) Transmitir o código-objeto por meio de transmissão ponto a ponto, desde que informe aos demais participantes onde o código-objeto e o Fonte Correspondente da obra estão sendo oferecidos ao público em geral gratuitamente segundo os termos da subseção 6d.

Uma parte separável do código-objeto cujo código-fonte esteja excluído do Fonte Correspondente por ser uma Biblioteca de Sistema não precisa ser incluída na transmissão da obra em código-objeto.

Um “Produto do Usuário” é (1) um “produto de consumo”, isto é, qualquer bem pessoal tangível normalmente utilizado para fins pessoais, familiares ou domésticos; ou (2) qualquer coisa projetada ou vendida para incorporação a uma residência. Ao determinar se um produto é um produto de consumo, casos duvidosos deverão ser resolvidos em favor da abrangência. Para um produto específico recebido por um usuário específico, “normalmente utilizado” refere-se a um uso típico ou comum daquela categoria de produto, independentemente da condição do usuário específico ou da forma pela qual ele efetivamente usa, espera usar ou se espera que use o produto. Um produto é um produto de consumo independentemente de possuir usos comerciais, industriais ou não relacionados ao consumo, a menos que esses usos representem o único modo significativo de utilização do produto.

“Informações de Instalação” de um Produto do Usuário significam quaisquer métodos, procedimentos, chaves de autorização ou outras informações necessárias para instalar e executar versões modificadas de uma obra abrangida nesse Produto do Usuário a partir de uma versão modificada de seu Fonte Correspondente. As informações deverão ser suficientes para assegurar que o funcionamento contínuo do código-objeto modificado não seja, em hipótese alguma, impedido ou prejudicado apenas pelo fato de a modificação ter sido realizada.

Se você transmitir uma obra em código-objeto nos termos desta seção em, com ou especificamente para uso em um Produto do Usuário, e a transmissão fizer parte de uma transação na qual o direito de posse e uso do Produto do Usuário seja transferido ao destinatário em caráter permanente ou por prazo determinado — independentemente da caracterização da transação —, o Fonte Correspondente transmitido nos termos desta seção deverá ser acompanhado das Informações de Instalação. Esse requisito não se aplica se nem você nem qualquer terceiro tiver capacidade de instalar código-objeto modificado no Produto do Usuário — por exemplo, se a obra tiver sido instalada em ROM.

O requisito de fornecer Informações de Instalação não inclui obrigação de continuar prestando suporte, garantia ou atualizações para uma obra que tenha sido modificada ou instalada pelo destinatário, nem para o Produto do Usuário no qual ela tenha sido modificada ou instalada. O acesso a uma rede pode ser negado quando a modificação em si afetar material e adversamente a operação da rede ou violar regras e protocolos de comunicação na rede.

O Fonte Correspondente transmitido e as Informações de Instalação fornecidas, de acordo com esta seção, deverão estar em formato publicamente documentado — com uma implementação disponível ao público na forma de código-fonte — e não deverão exigir senha ou chave especial para desempacotamento, leitura ou cópia.

### 7. Termos adicionais

“Permissões adicionais” são termos que complementam os termos desta Licença ao criar exceções a uma ou mais de suas condições. Permissões adicionais aplicáveis a todo o Programa deverão ser tratadas como se estivessem incluídas nesta Licença, na medida em que forem válidas segundo a legislação aplicável. Se permissões adicionais se aplicarem apenas a parte do Programa, essa parte poderá ser utilizada separadamente segundo essas permissões, mas o Programa como um todo continuará sujeito a esta Licença sem considerar as permissões adicionais.

Quando você transmitir uma cópia de uma obra abrangida, poderá, a seu critério, remover quaisquer permissões adicionais dessa cópia ou de qualquer parte dela. Permissões adicionais podem ser redigidas de forma a exigir sua própria remoção em determinados casos quando você modificar a obra. Você pode acrescentar permissões adicionais a material adicionado por você a uma obra abrangida, desde que possua ou possa conceder a autorização de direitos autorais apropriada para esse material.

Não obstante qualquer outra disposição desta Licença, para material que você adicionar a uma obra abrangida, você poderá — se autorizado pelos titulares dos direitos autorais desse material — complementar os termos desta Licença com termos que:

* a) excluam garantia ou limitem responsabilidade de forma diferente das seções 15 e 16 desta Licença; ou
* b) exijam a preservação de avisos legais razoáveis específicos ou atribuições de autoria nesse material ou nos Avisos Legais Apropriados apresentados por obras que o contenham; ou
* c) proíbam declaração falsa sobre a origem desse material ou exijam que versões modificadas desse material sejam razoavelmente identificadas como diferentes da versão original; ou
* d) limitem o uso, para fins publicitários, de nomes de licenciadores ou autores do material; ou
* e) recusem conceder direitos sob a legislação de marcas para uso de determinados nomes comerciais, marcas registradas ou marcas de serviço; ou
* f) exijam indenização dos licenciadores e autores desse material por qualquer pessoa que transmita o material — ou versões modificadas dele — assumindo contratualmente responsabilidade perante o destinatário, na medida da responsabilidade que essas obrigações contratuais imponham diretamente aos licenciadores e autores.

Todos os demais termos adicionais não permissivos são considerados “restrições adicionais” no sentido da seção 10. Se o Programa, tal como você o recebeu, ou qualquer parte dele, contiver um aviso informando que é regido por esta Licença juntamente com um termo que constitua restrição adicional, você poderá remover esse termo. Se um documento de licença contiver uma restrição adicional, mas permitir relicenciamento ou transmissão sob esta Licença, você poderá adicionar a uma obra abrangida material regido pelos termos daquele documento, desde que a restrição adicional não sobreviva ao relicenciamento ou à transmissão.

Se você acrescentar termos a uma obra abrangida conforme esta seção, deverá incluir, nos arquivos-fonte pertinentes, uma declaração dos termos adicionais aplicáveis a esses arquivos ou um aviso indicando onde encontrar os termos aplicáveis.

Termos adicionais, permissivos ou não permissivos, podem ser apresentados na forma de uma licença escrita separada ou declarados como exceções; os requisitos acima se aplicam em qualquer caso.

### 8. Extinção

Você não pode propagar ou modificar uma obra abrangida, exceto conforme expressamente previsto nesta Licença. Qualquer tentativa de propagá-la ou modificá-la de outra forma é inválida e extinguirá automaticamente seus direitos sob esta Licença, incluindo quaisquer licenças de patente concedidas nos termos do terceiro parágrafo da seção 11.

Contudo, se você cessar toda violação desta Licença, sua licença concedida por um determinado titular de direitos autorais será restabelecida (a) provisoriamente, a menos que e até que o titular encerre explícita e definitivamente sua licença; e (b) permanentemente, se o titular não lhe notificar a violação por algum meio razoável antes de 60 dias após a cessação.

Além disso, sua licença concedida por um determinado titular de direitos autorais será restabelecida permanentemente se o titular lhe notificar a violação por algum meio razoável, se esta for a primeira vez que você recebe desse titular aviso de violação desta Licença — para qualquer obra — e se você sanar a violação em até 30 dias após receber o aviso.

A extinção dos seus direitos nos termos desta seção não extingue as licenças das partes que tenham recebido de você cópias ou direitos nos termos desta Licença. Se seus direitos tiverem sido extintos e não forem permanentemente restabelecidos, você não estará qualificado para receber novas licenças sobre o mesmo material conforme a seção 10.

### 9. Aceitação não exigida para possuir cópias

Você não é obrigado a aceitar esta Licença para receber ou executar uma cópia do Programa. A propagação incidental de uma obra abrangida que ocorra apenas como consequência do uso de transmissão ponto a ponto para receber uma cópia também não exige aceitação. Entretanto, nada além desta Licença lhe concede permissão para propagar ou modificar qualquer obra abrangida. Essas ações violam direitos autorais caso você não aceite esta Licença. Portanto, ao modificar ou propagar uma obra abrangida, você manifesta sua aceitação desta Licença para fazê-lo.

### 10. Licenciamento automático de destinatários subsequentes

Sempre que você transmitir uma obra abrangida, o destinatário receberá automaticamente dos licenciadores originais uma licença para executar, modificar e propagar essa obra, sujeita a esta Licença. Você não é responsável por fazer com que terceiros cumpram esta Licença.

Uma “transação de entidade” é uma transação que transfira o controle de uma organização, ou substancialmente todos os ativos de uma organização, ou que subdivida uma organização, ou funda organizações. Se a propagação de uma obra abrangida resultar de uma transação de entidade, cada parte da transação que receber uma cópia da obra também receberá quaisquer licenças sobre a obra que o antecessor jurídico dessa parte possuía ou podia conceder segundo o parágrafo anterior, além do direito de obter do antecessor o Fonte Correspondente da obra, se o antecessor o possuir ou puder obtê-lo mediante esforços razoáveis.

Você não pode impor quaisquer restrições adicionais ao exercício dos direitos concedidos ou afirmados sob esta Licença. Por exemplo, você não pode impor taxa de licença, royalties ou outra cobrança pelo exercício dos direitos concedidos sob esta Licença; e não pode iniciar litígio — incluindo pedido ou reconvenção em processo judicial — alegando que qualquer reivindicação de patente é violada pela fabricação, uso, venda, oferta para venda ou importação do Programa ou de qualquer parte dele.

### 11. Patentes

Um “contribuidor” é um titular de direitos autorais que autoriza, sob esta Licença, o uso do Programa ou de uma obra na qual o Programa se baseie. A obra assim licenciada é chamada de “versão do contribuidor”.

As “reivindicações essenciais de patente” de um contribuidor são todas as reivindicações de patente pertencentes ao contribuidor ou por ele controladas, adquiridas atualmente ou no futuro, que seriam infringidas por alguma forma de fabricar, usar ou vender sua versão do contribuidor permitida por esta Licença; não incluem, contudo, reivindicações que somente seriam infringidas como consequência de modificações posteriores da versão do contribuidor. Para os fins desta definição, “controle” inclui o direito de conceder sublicenças de patente de forma compatível com os requisitos desta Licença.

Cada contribuidor concede a você uma licença de patente não exclusiva, mundial e livre de royalties, sob as reivindicações essenciais de patente do contribuidor, para fabricar, usar, vender, oferecer para venda, importar e, de qualquer outra forma, executar, modificar e propagar o conteúdo de sua versão do contribuidor.

Nos três parágrafos seguintes, uma “licença de patente” significa qualquer acordo ou compromisso expresso, qualquer que seja sua denominação, de não fazer valer uma patente — como uma permissão expressa para praticar uma patente ou um compromisso de não processar por infração de patente. “Conceder” uma licença de patente a uma parte significa celebrar tal acordo ou compromisso de não fazer valer uma patente contra essa parte.

Se você transmitir uma obra abrangida apoiando-se conscientemente em uma licença de patente e o Fonte Correspondente da obra não estiver disponível para que qualquer pessoa o copie gratuitamente e segundo os termos desta Licença, por meio de um servidor de rede publicamente acessível ou outro meio prontamente acessível, então você deverá: (1) fazer com que o Fonte Correspondente seja disponibilizado dessa forma; ou (2) providenciar para que deixe de se beneficiar da licença de patente em relação a essa obra específica; ou (3) providenciar, de modo compatível com os requisitos desta Licença, a extensão da licença de patente aos destinatários subsequentes. “Apoiando-se conscientemente” significa que você tem conhecimento efetivo de que, sem a licença de patente, sua transmissão da obra abrangida em determinado país, ou o uso da obra abrangida por seu destinatário nesse país, infringiria uma ou mais patentes identificáveis naquele país que você tenha motivos para acreditar serem válidas.

Se, em razão de ou em conexão com uma única transação ou acordo, você transmitir ou propagar mediante aquisição uma obra abrangida e conceder uma licença de patente a algumas das partes que recebem a obra abrangida autorizando-as a usar, propagar, modificar ou transmitir uma cópia específica da obra abrangida, a licença de patente que você conceder será automaticamente estendida a todos os destinatários da obra abrangida e de obras nela baseadas.

Uma licença de patente é “discriminatória” se não incluir em seu âmbito de proteção, proibir o exercício ou estiver condicionada ao não exercício de um ou mais dos direitos especificamente concedidos sob esta Licença. Você não pode transmitir uma obra abrangida se for parte de um acordo com terceiro que atue no negócio de distribuição de software, pelo qual você faça pagamento ao terceiro com base na extensão de sua atividade de transmissão da obra e pelo qual o terceiro conceda a qualquer das partes que receberiam de você a obra abrangida uma licença de patente discriminatória: (a) em conexão com cópias da obra abrangida transmitidas por você ou cópias produzidas a partir dessas cópias; ou (b) principalmente para e em conexão com produtos específicos ou compilações que contenham a obra abrangida, salvo se você tiver celebrado esse acordo, ou a licença de patente tiver sido concedida, antes de 28 de março de 2007.

Nada nesta Licença será interpretado como exclusão ou limitação de qualquer licença implícita ou de outras defesas contra infração que de outro modo lhe possam estar disponíveis segundo a legislação de patentes aplicável.

### 12. Não abrir mão da liberdade de terceiros

Se condições lhe forem impostas — por ordem judicial, acordo ou de outra forma — e contradisserem as condições desta Licença, elas não o isentam das condições desta Licença. Se você não puder transmitir uma obra abrangida de forma a cumprir simultaneamente suas obrigações sob esta Licença e quaisquer outras obrigações pertinentes, então, como consequência, você não poderá transmitir a obra. Por exemplo, se você aceitar termos que o obriguem a cobrar royalties pela transmissão posterior daqueles a quem transmitir o Programa, a única forma de satisfazer tanto esses termos quanto esta Licença será abster-se inteiramente de transmitir o Programa.

### 13. Uso com a GNU Affero General Public License

Não obstante qualquer outra disposição desta Licença, você tem permissão para vincular ou combinar qualquer obra abrangida com uma obra licenciada sob a versão 3 da GNU Affero General Public License em uma única obra combinada e transmitir a obra resultante. Os termos desta Licença continuarão a se aplicar à parte que seja a obra abrangida, mas os requisitos especiais da seção 13 da GNU Affero General Public License relativos à interação por rede serão aplicáveis à combinação como um todo.

### 14. Versões revisadas desta Licença

A Free Software Foundation pode publicar periodicamente versões revisadas e/ou novas da GNU General Public License. Essas novas versões terão espírito semelhante ao da versão atual, mas poderão diferir em detalhes para tratar de novos problemas ou preocupações.

Cada versão recebe um número de versão distinto. Se o Programa especificar que determinada versão numerada da GNU General Public License “ou qualquer versão posterior” se aplica a ele, você poderá escolher seguir os termos e condições daquela versão numerada ou de qualquer versão posterior publicada pela Free Software Foundation. Se o Programa não especificar um número de versão da GNU General Public License, você poderá escolher qualquer versão já publicada pela Free Software Foundation.

Se o Programa especificar que um representante pode decidir quais futuras versões da GNU General Public License poderão ser utilizadas, a declaração pública de aceitação de uma versão feita por esse representante autorizará permanentemente você a escolher essa versão para o Programa.

Versões posteriores da licença podem conceder permissões adicionais ou diferentes. Contudo, nenhuma obrigação adicional é imposta a qualquer autor ou titular de direitos autorais em razão de sua escolha de seguir uma versão posterior.

### 15. Exclusão de garantia

NÃO HÁ GARANTIA PARA O PROGRAMA, NA EXTENSÃO PERMITIDA PELA LEGISLAÇÃO APLICÁVEL. EXCETO QUANDO EXPRESSAMENTE DECLARADO POR ESCRITO, OS TITULARES DOS DIREITOS AUTORAIS E/OU OUTRAS PARTES FORNECEM O PROGRAMA “COMO ESTÁ”, SEM GARANTIA DE QUALQUER NATUREZA, EXPRESSA OU IMPLÍCITA, INCLUINDO, SEM LIMITAÇÃO, AS GARANTIAS IMPLÍCITAS DE COMERCIALIZAÇÃO E ADEQUAÇÃO A UMA FINALIDADE ESPECÍFICA. TODO O RISCO QUANTO À QUALIDADE E AO DESEMPENHO DO PROGRAMA É SEU. SE O PROGRAMA SE MOSTRAR DEFEITUOSO, VOCÊ ASSUME O CUSTO DE TODA MANUTENÇÃO, REPARO OU CORREÇÃO NECESSÁRIOS.

### 16. Limitação de responsabilidade

EM NENHUM CASO, SALVO QUANDO EXIGIDO PELA LEGISLAÇÃO APLICÁVEL OU ACORDADO POR ESCRITO, QUALQUER TITULAR DE DIREITOS AUTORAIS OU QUALQUER OUTRA PARTE QUE MODIFIQUE E/OU TRANSMITA O PROGRAMA CONFORME PERMITIDO ACIMA SERÁ RESPONSÁVEL PERANTE VOCÊ POR DANOS, INCLUINDO QUAISQUER DANOS GERAIS, ESPECIAIS, INCIDENTAIS OU CONSEQUENCIAIS DECORRENTES DO USO OU DA INCAPACIDADE DE USAR O PROGRAMA — INCLUINDO, SEM LIMITAÇÃO, PERDA DE DADOS, DADOS TORNADOS IMPRECISOS, PERDAS SOFRIDAS POR VOCÊ OU POR TERCEIROS OU FALHA DO PROGRAMA EM OPERAR COM QUALQUER OUTRO PROGRAMA —, MESMO QUE ESSE TITULAR OU ESSA OUTRA PARTE TENHA SIDO AVISADO DA POSSIBILIDADE DE TAIS DANOS.

### 17. Interpretação das seções 15 e 16

Se a exclusão de garantia e a limitação de responsabilidade estabelecidas acima não puderem produzir efeitos jurídicos locais conforme seus próprios termos, os tribunais competentes deverão aplicar a legislação local que mais se aproxime de uma renúncia absoluta de toda responsabilidade civil relacionada ao Programa, salvo se uma garantia ou assunção de responsabilidade acompanhar uma cópia do Programa em troca de pagamento.

## FIM DOS TERMOS E CONDIÇÕES

## Como aplicar estes termos aos seus novos programas

Se você desenvolver um novo programa e quiser que ele seja da maior utilidade possível para o público, a melhor forma de alcançar esse objetivo é torná-lo software livre que todos possam redistribuir e modificar sob estes termos.

Para isso, anexe ao programa avisos como os seguintes. É mais seguro anexá-los ao início de cada arquivo-fonte para declarar da forma mais eficaz a exclusão de garantia; cada arquivo deve conter ao menos a linha de copyright e uma indicação de onde o aviso completo pode ser encontrado.

```text
<uma linha com o nome do programa e uma breve descrição do que ele faz.>
Copyright (C) <ano> <nome do autor>

This program is free software: you can redistribute it and/or modify
it under the terms of the GNU General Public License as published by
the Free Software Foundation, either version 3 of the License, or
(at your option) any later version.

This program is distributed in the hope that it will be useful,
but WITHOUT ANY WARRANTY; without even the implied warranty of
MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
GNU General Public License for more details.

You should have received a copy of the GNU General Public License
along with this program. If not, see <https://www.gnu.org/licenses/>.
```

Em português, o sentido seria:

```text
<uma linha com o nome do programa e uma breve descrição do que ele faz.>
Copyright (C) <ano> <nome do autor>

Este programa é software livre: você pode redistribuí-lo e/ou modificá-lo
sob os termos da GNU General Public License conforme publicada pela
Free Software Foundation, seja a versão 3 da Licença ou, a seu critério,
qualquer versão posterior.

Este programa é distribuído na esperança de que seja útil, mas SEM
QUALQUER GARANTIA; inclusive sem a garantia implícita de COMERCIALIZAÇÃO
ou ADEQUAÇÃO A UMA FINALIDADE ESPECÍFICA. Consulte a GNU General Public
License para mais detalhes.

Você deve ter recebido uma cópia da GNU General Public License junto com
este programa. Caso contrário, consulte <https://www.gnu.org/licenses/>.
```

Adicione também informações sobre como entrar em contato com você por meios eletrônicos e em papel.

Se o programa interagir por terminal, faça com que ele apresente um aviso curto quando iniciar em modo interativo, semelhante a:

```text
<program> Copyright (C) <year> <name of author>
This program comes with ABSOLUTELY NO WARRANTY; for details type `show w'.
This is free software, and you are welcome to redistribute it
under certain conditions; type `show c' for details.
```

Os comandos hipotéticos `show w` e `show c` devem exibir as partes apropriadas da GNU General Public License. Evidentemente, os comandos reais do programa podem ser diferentes; em uma interface gráfica, poderia ser utilizada uma caixa “Sobre”.

Você também deve obter, se necessário, uma declaração de renúncia de direitos autorais de seu empregador — se trabalhar como programador — ou de sua instituição de ensino. Para mais informações sobre como aplicar e cumprir a GNU GPL, consulte <https://www.gnu.org/licenses/>.

A GNU General Public License não permite incorporar seu programa a programas proprietários. Se seu programa for uma biblioteca de sub-rotinas, talvez você considere mais útil permitir a vinculação de aplicações proprietárias à biblioteca. Se esse for seu objetivo, use a GNU Lesser General Public License em vez desta Licença. Antes disso, consulte <https://www.gnu.org/licenses/why-not-lgpl.html>.

---

**Nota desta tradução:** esta versão em português brasileiro é exclusivamente informativa. O arquivo `LICENSE.md`, contendo o texto original em inglês da GNU GPL versão 3, é a referência juridicamente governante para o projeto.

================================================================================
 BUILDER BRIDGE BR — AVISO DO PROJETO / TERCEIROS / BRASIL
================================================================================

Licenciamento do projeto
------------------------
O Builder Bridge BR e o rad-tools.ps1 são distribuídos sob a GNU GPL versão 3
SOMENTE (SPDX-License-Identifier: GPL-3.0-only). O texto original em inglês da
GPL é o texto juridicamente governante. A tradução acima é não oficial e serve
apenas para facilitar a compreensão.

A escolha GPL-3.0-only busca manter livres as versões distribuídas e obras
derivadas abrangidas pela GPL, nas condições de copyleft da GPLv3. Isso não
significa que toda modificação privada ou exclusivamente interna tenha de ser
publicada; as obrigações de disponibilização de fonte dependem das regras de
transmissão/distribuição previstas na GPLv3.

Patentes
--------
A seção 11 da GPLv3 contém licença expressa de patentes concedida por
contribuidores quanto às reivindicações essenciais descritas pela licença. A
GPLv3 não cria, registra nem garante a existência de uma patente.

Contexto jurídico brasileiro — informativo
-------------------------------------------
A Lei brasileira nº 9.609/1998, art. 2º, estabelece regime específico de
proteção da propriedade intelectual de programas de computador, e o § 3º do
mesmo artigo dispõe que essa proteção independe de registro. A Lei nº
9.610/1998, art. 7º, XII, também inclui programas de computador entre as obras
intelectuais protegidas, observada a legislação específica. Já a Lei nº
9.279/1996, art. 10, V, estabelece que 'programas de computador em si' não são
considerados invenção nem modelo de utilidade.

Essas referências são de legislação brasileira e são apresentadas apenas para
contextualização. Elas não constituem parecer jurídico e não transformam a
cláusula de patentes da GPL em registro ou concessão de patente.

Fontes oficiais brasileiras:
  https://www.planalto.gov.br/ccivil_03/leis/l9609.htm
  https://www.planalto.gov.br/ccivil_03/leis/l9610.htm
  https://www.planalto.gov.br/ccivil_03/leis/l9279.htm

Software e marcas de terceiros
-------------------------------
A GPL deste projeto não relicencia software de terceiros apenas porque o
Builder Bridge BR o localiza, executa ou integra. RAD Studio, C++Builder,
Delphi, toolchains Embarcadero/Idera, produtos Microsoft, SDKs, bibliotecas de
componentes, debuggers, runtimes e demais materiais de terceiros permanecem
sujeitos às respectivas licenças/EULAs. O Builder Bridge BR é independente e
não oficial e não distribui componentes proprietários do toolchain RAD Studio
como se fossem código GPL do projeto.

Portal jurídico Embarcadero/Idera:
  https://www.ideracorp.com/legal/embarcadero

Projetos do usuário
-------------------
Ler, editar, compilar ou gerar metadados para .cbproj, .groupproj, arquivos C++,
Delphi ou outros arquivos do usuário não relicencia automaticamente o projeto
do usuário sob GPL.

NÃO É CONSULTORIA JURÍDICA
--------------------------
Este aviso é informativo e não substitui orientação jurídica profissional.
================================================================================

'@
}

function Show-License {
    param(
        [AllowEmptyString()]
        [string]$Language = "en"
    )

    $resolved = Resolve-LicenseLanguage -Language $Language

    if ($resolved -eq "pt-br") {
        Write-Host (Get-LicenseTextPortugueseBrazil)
        return
    }

    Write-Host (Get-LicenseTextEnglish)
}

function Show-Help {
    # Clear-Host

    $helpText = @"
================================================================================
    👨🏻‍💻 RAD TOOLS - C++Builder / RAD Studio + VS Code / CLion
================================================================================

USO
  .\$script:ToolName <ação> [opções]

🧼 AÇÕES DE LIMPEZA🧹
  --clean            -c   /clean       /c
      Remove permanentemente, com Remove-Item:
      .pch .res .tds .map .ils .ilf .ild .ilc
      + o último .exe gerado na pasta de saída da configuração.

  --clean-all        -C   /clean-all   /C
      Faz tudo do --clean e remove tambem TODOS os .obj.

🏗️ AÇÕES DE COMPILAÇÃO 🚧
  --make             -M   /make        /M
      1. Localiza a pasta de saída <Platform>\<Config> (ou equivalente).
      2. Se ela existir, executa a limpeza do --clean.
      3. Executa MSBuild /t:Make.
      NÃO usa /t:Clean.

  --build            -B   /build       /B
      1. Localiza a pasta de saída <Platform>\<Config> (ou equivalente).
      2. Se ela existir, executa a limpeza do --clean-all.
      3. Executa MSBuild /t:Build.
      NÃO usa /t:Clean.

🏗️ COMPILACAO DE UM UNICO CPP 📝
  --code-file <cpp>  -F <cpp>  /code-file <cpp>  /F <cpp>
      Compila SOMENTE o .cpp informado para .obj usando:
          MSBuild /t:MakeOne /p:FileToCompile=<arquivo>
      O .cpp precisa existir e estar cadastrado no .cbproj.
      Isso reaproveita Includes, Defines, PCH e opções do próprio projeto.

🆕 CRIAÇÃO DE ARQUIVOS / UNITS / PASTAS VIRTUAIS
  --new-cpp-unit <Nome>
      Cria Nome.cpp + Nome.h usando o template padrão do C++Builder e cadastra
      a Unit no cbproj. O nome é case-sensitive.

  --new-cpp-file <Nome[.cpp]>
      Cria um .cpp individual vazio e cadastra no cbproj.

  --new-header-file <Nome.h|Nome.hpp>
      Cria um header individual vazio e cadastra no cbproj.

  --new-delphi-unit <Nome>
      Cria Nome.pas com unit/interface/implementation/end e cadastra como DelphiCompile.

  --new-virtual-folder <Pasta\\Subpasta>
      Cria/reutiliza VFOLDERs no cbproj. Pasta virtual de primeiro nível também
      cria diretório físico. Para subpasta, o diretório físico só é criado quando
      o caminho físico do pai já existe; caso contrário fica somente virtual.

  --new-item-directory <diretório>
      Diretório físico opcional para os novos arquivos. Deve estar dentro da raiz
      do cbproj.

  --virtual-folder <Pasta\\Subpasta>
      Associa explicitamente o novo arquivo/Unit a uma VFOLDER já existente.
      Sem --new-item-directory, procura o maior prefixo físico existente da
      VFOLDER de forma case-insensitive. Se nenhum primeiro segmento existir,
      cria o arquivo na raiz física do cbproj. Se houver prefixo físico, cria as
      subpastas restantes preservando exatamente o case informado.

↕️ MOVIMENTAÇÃO VIRTUAL / DRAG-AND-DROP
  --move-project-item <arquivo|unit>
      Move arquivo/Unit já cadastrado para outra VFOLDER ou para a raiz.
      Pode ser repetido. Arquivos físicos NÃO são movidos.

  --move-virtual-folder <Pasta\Subpasta|GUID>
      Move uma VFOLDER inteira, preservando o GUID, subpastas e associações.
      Pode ser repetido. Não move diretórios físicos.

  Destino obrigatório:
      --to-virtual-folder <Pasta\Subpasta|GUID>
      --to-project-root

  Exemplos:
      .\$script:ToolName --project ".\Projeto.cbproj" --move-project-item ".\Foo.cpp" --to-virtual-folder "Rotinas\Importacao"
      .\$script:ToolName --project ".\Projeto.cbproj" --move-virtual-folder "Rotinas\Antigas" --to-virtual-folder "Arquivo"
      .\$script:ToolName --project ".\Projeto.cbproj" --move-virtual-folder "{GUID}" --to-project-root

🏗️ CADASTRO / REMOÇÃO DE ARQUIVOS C++ NO CBPROJ 🎯
  --add-code-file <arquivo>  -A <arquivo>  /add-code-file <arquivo>  /A <arquivo>
      Aceita .cpp, .h, .hpp e .pas explicitamente informados.
      Unit sem DFM = SOMENTE par case-sensitive Nome.cpp + Nome.h.
      O .cpp fica como nó principal e recebe <DependentOn>Nome.h</DependentOn>.
      .hpp NÃO forma Unit: é cadastrado como header individual.
      .cpp sem .h correspondente continua sendo cadastrado individualmente.
      Para a IDE agrupar corretamente as guias CPP/H, o .h deve usar o header
      guard tradicional do C++Builder (ex.: CmdUtilsH para CmdUtils.cpp/.h).
      Pode ser repetido várias vezes na mesma chamada.

  --generate-delphi-hpp <unit.pas>  -DH <unit.pas>  /generate-delphi-hpp <unit.pas>  /DH <unit.pas>
      Para uma Unit Delphi já cadastrada dentro do cbproj C++:
        - compila via Delphi compiler com -JPHNE;
        - gera o .hpp para consumo do C++;
        - gera o objeto nativo do target (.obj/.o);
        - garante o objeto na pasta de saída Platform\Config;
        - cadastra o .hpp no cbproj, preservando a pasta virtual do .pas.
      Pode ser repetido.

  --remove-code-file <arquivo|unit>  -RC <valor>  /remove-code-file <valor>  /RC <valor>
      Remove a entrada completamente do .cbproj.
      NÃO apaga o arquivo físico do disco.
      O item deixa de aparecer no RAD Studio e deixa de participar da compilação.
      Pode localizar por caminho, pasta virtual, nome do arquivo ou nome da Unit.

  --remove-code-from-build <arquivo|unit>  -RB <valor>  /remove-code-from-build <valor>  /RB <valor>
      Mantém o item visível no projeto/RAD Studio, mas remove o CPP de @(CppCompile).
      Assim o CPP/Unit não é compilado pelo Build/Make desse projeto.
      Para reativar depois, execute --add-code-file/-A no CPP novamente.

      O script NUNCA adiciona ou remove arquivos por conta própria.

🏗️ PROJETO / PLATAFORMA / CONFIGURAÇÃO 🛠️💻🚧
  --project <cbproj>      -Pj <cbproj>   /project <cbproj>
      Usa explicitamente o .cbproj informado.
      Sem esta opção o script tenta localizar o projeto a partir:
        - da pasta atual;
        - da raíz associada ao VS Code, quando detectável;
        - da pasta pai de .vscode, quando o script estiver nela;
        - dos diretorios-pai da sessão atual.

  --target <platform> <config>    /target <platform> <config>
      Seleciona um target SOMENTE para a execução atual.
      NÃO altera Platform/Config ativas gravadas no cbproj.
      Ideal para menus de Build/Make/Clean da extensão.

      Exemplo:
        .\$script:ToolName --target Win64 Debug --make

  --set-target <platform> <config>    /set-target <platform> <config>
      Define atomicamente Platform + Config como target padrão/ativo no cbproj.
      Não compila por si só.

      Exemplo:
        .\$script:ToolName --set-target Win64 Debug

  --platform / --config
      Platform e Config padrão NÃO são inventados pelo rad-tools.
      Quando nenhum valor é informado para uma compilação, o script lê a
      seleção ativa gravada no próprio .cbproj pelo RAD Studio.


🎯 SELEÇÃO / CONSULTA DE PLATFORM E CONFIG
  --platform <nome>  -P <nome>  /platform <nome>  /P <nome>
      Sozinho COM valor: grava a Platform ativa no .cbproj, preservando o case
      oficial cadastrado pelo RAD Studio.

  --platform
      Sem valor: lista todas as Platforms. A ativa recebe '*'.

  --platform=
      Com '=' vazio: mostra somente a Platform ativa.

  --config <nome>  -G <nome>  /config <nome>  /G <nome>
      Com valor: grava apenas a Config ativa. Não muda Platform.

  --config
      Sem valor: precisa estar acompanhado de --platform.
      --platform Win64 --config lista as Configs válidas para Win64.
      --platform --config lista a matriz inteira Platform x Config.

  --config=
      Com '=' vazio: mostra somente a Config ativa.

  IMPORTANTE:
      --platform Win64 --config Release valida Release para Win64, porém grava
      SOMENTE Config. A Platform ativa do RAD Studio não é alterada.


🌱 AMBIENTE / .ENV
  O rad-tools procura primeiro um .env na raiz atual/workspace/groupproj e,
  se necessário, sobe pelos diretórios-pai.

  Precedência:
      Sistema/Usuário
          < sessão do VS Code
          < .env do workspace
          < parâmetros explícitos da CLI

  Variáveis recomendadas:
      RAD_BDS       = instalação do RAD Studio/C++Builder a usar
      RAD_CBPROJ    = cbproj padrão/principal
      RAD_GROUPPROJ = groupproj do workspace (opcional)

  Caminhos relativos em RAD_CBPROJ/RAD_GROUPPROJ/RAD_BDS dentro do .env
  são resolvidos a partir da pasta em que o .env está.

🧠 INTELLISENSE C++BUILDER / VS CODE
  --generate-cpp-properties  -CP  /generate-cpp-properties  /CP
  --cpp-properties

      Gera/atualiza automaticamente:

        .vscode\c_cpp_properties.json
        .vscode\embarcadero_compat.h

      O gerador combina:
        1. propriedades reais do cbproj;
        2. árvore MSBuild pré-processada (/pp), incluindo .props/.targets
           importados pelo projeto e pelos componentes instalados;
        3. ambiente real carregado pelo rsvars.bat da instalação selecionada;
        4. includes/search paths/library paths efetivos da árvore de build;
        5. includes padrões do RAD Studio/C++Builder;
        6. includes externos/terceiros declarados ou importados pelo projeto;
        7. profile de compatibilidade do Builder Bridge BR para o parser do
           Microsoft C/C++ IntelliSense.

      O objetivo é descobrir dependências pelo próprio grafo de build, sem
      manter uma lista fixa de vendors como FastReport, TMS, IPWorks, Boost,
      SynEdit, TComPortDrv etc.

      O c_cpp_properties.json contém uma configuração para cada combinação
      Platform x Config do cbproj.

      Includes externos recebem também uma entrada recursiva "/**". Isso ajuda
      componentes de terceiros que usam #include "arquivo.hpp" entre headers
      em subpastas, mesmo quando o compilador do RAD encontra esses arquivos
      através de seu conjunto completo de include paths.

      Os arquivos existentes são preservados em backup:
        *.builder-bridge-YYYYMMDD-HHMMSS.bak

      O embarcadero_compat.h é SOMENTE para IntelliSense. Ele nunca é passado
      ao MSBuild/BCC/DCC pelo rad-tools.

🧰 VERSÕES DO RAD STUDIO / C++BUILDER
  --rad-versions           /rad-versions
      Lista TODAS as instalações utilizáveis do RAD Studio/C++Builder detectadas
      nesta máquina, sem exigir .cbproj. A tabela inclui, quando disponível no
      cbversions.json ao lado do rad-tools.ps1:
        - versão interna do Studio;
        - nome comercial do C++Builder;
        - codinome;
        - ano de lançamento;
        - observações;
        - presença do bds.exe;
        - origem da descoberta;
        - caminho da instalação.

      Se uma versão instalada ainda não existir no cbversions.json, o comando
      mantém o fallback tradicional e a exibe como RAD Studio <versão>.

  --rad-versions --json
      Retorna a mesma descoberta em JSON para consumo programático.
      O stdout fica limpo, seguindo o mesmo padrão de --project-info --json.

🔎 PROJECT INFO / API PARA A EXTENSÃO
  --project-info           /project-info
      Exibe uma radiografia legível do cbproj:
        - identidade do projeto;
        - Platform/Config ativas;
        - versões do RAD Studio/C++Builder detectadas;
        - matriz Platform x Config;
        - compilador esperado;
        - se o target é tecnicamente depurável;
        - formato de símbolos esperado;
        - diretório de saída/EXE;
        - resumo dos arquivos e pastas virtuais.

  --project-info --json
      Retorna a mesma radiografia em JSON para consumo programático.

      Em JSON o stdout fica LIMPO:
        - sem mensagens do .env;
        - sem banner/toolchain;
        - sem "Tempo decorrido".

      O JSON usa schemaVersion=1.
      --json é válido junto com --project-info ou --rad-versions.

💡 MODIFICADORES
  --verbose          -V   /verbose      /V
      Mostra a saída completa do MSBuild no terminal, inclusive warnings.
      Sem --verbose, o terminal mostra essencialmente:
        - arquivos .cpp sendo compilados;
        - erros/fatais;
        - resumo final.
      Warnings são gravados em:
        .vscode\rad-tools-warnings.log

  --run              -R   /run          /R
      Depois de --make ou --build, executa o .exe gerado SEM debugger.

  --deps             -D   /deps         /D
      Exibe tabela de dependências/unidades:
        Visual Unit
        Unit
        Pair (não-Unit)
        Single Header File
        Single C++ file

  --license [en|pt|br]    /license [en|pt|br]
      Exibe a GNU GPL v3 (GPL-3.0-only) + aviso detalhado sobre ferramentas externas,
      redistribuição, licenciamento Embarcadero/Idera, marcas, debug e
      artefatos gerados.
      Sem idioma, usa inglês.
      pt e br exibem a tradução não oficial em português brasileiro.
      Este comando é informativo e não exige cbproj nem RAD Studio instalado.

  --help             -h   /help         /?
      Exibe esta ajuda.

👇🏻 EXEMPLOS 👇🏻
  👉🏻 Make Release usando a plataforma padrão do cbproj:
  .\$script:ToolName --make

  👉🏻 Make Release Win32:
  .\$script:ToolName --make --platform Win32

  👉🏻 Build manualmente "do zero" nos objetos:
  .\$script:ToolName -B -P Win32

  👉🏻 Apenas limpar artefatos, sem compilar:
  .\$script:ToolName -c -P Win32

  👉🏻 Limpar artefatos + .obj, sem compilar:
  .\$script:ToolName -C -P Win32

  👉🏻 Compilar uma unica unit para OBJ:
  .\$script:ToolName -F ".\Fontes\MinhaUnit.cpp" -P Win32

  👉🏻 Adicionar código Delphi intruso (.pas) ao projeto C++ e gerar HPP/OBJ:
  .\$script:ToolName --add-code-file ".\Fontes\MinhaUnitDelphi.pas"

  👉🏻 Regenerar HPP/OBJ de uma Unit Delphi já cadastrada:
  .\$script:ToolName --generate-delphi-hpp ".\Fontes\MinhaUnitDelphi.pas"
  .\$script:ToolName -DH ".\Fontes\MinhaUnitDelphi.pas"

  👉🏻 Adicionar explicitamente uma Unit CPP + H ao projeto:
  .\$script:ToolName --add-code-file ".\Fontes\MinhaNovaClasse.cpp"

  👉🏻 Adicionar um CPP individual:
  .\$script:ToolName --add-code-file ".\Fontes\ArquivoSozinho.cpp"

  👉🏻 Adicionar um Header individual:
  .\$script:ToolName --add-code-file ".\Fontes\MeuHeader.hpp"

  👉🏻 Remover uma Unit/arquivo completamente do cbproj:
  .\$script:ToolName --remove-code-file ".\Fontes\MinhaNovaClasse.cpp"

  👉🏻 Manter no RAD Studio, mas remover da compilação:
  .\$script:ToolName --remove-code-from-build ".\Fontes\MinhaNovaClasse.cpp"

  👉🏻 Adicionar dois arquivos e depois Make:
  .\$script:ToolName -A ".\A.cpp" -A ".\B.hpp" -M -P Win32

  👉🏻 Projeto fora da pasta corrente:
  .\$script:ToolName -M --project "D:\Fontes\SDSuper\SDSuper.cbproj" -P Win32

  👉🏻 Make + executar sem depurador:
  .\$script:ToolName -M -P Win32 --run


  👉🏻 Executar Make em um target sem alterar o padrão do cbproj:
  .\$script:ToolName --target Win64 Debug --make

  👉🏻 Limpar artefatos + OBJ de um target sem alterar o padrão:
  .\$script:ToolName --target Win64 Debug --clean-all

  👉🏻 Definir atomicamente Win64/Debug como target padrão:
  .\$script:ToolName --set-target Win64 Debug

  👉🏻 Ver Platforms e marcar a ativa:
  .\$script:ToolName --platform

  👉🏻 Ver toda a matriz Platform x Config:
  .\$script:ToolName --platform --config

  👉🏻 Ver Configs disponíveis para Win64:
  .\$script:ToolName --platform Win64 --config

  👉🏻 Tornar Win64 a Platform ativa do RAD Studio:
  .\$script:ToolName --platform Win64

  👉🏻 Trocar somente Config para Debug:
  .\$script:ToolName --config Debug

  👉🏻 Validar Release para Win64 e alterar somente a Config:
  .\$script:ToolName --platform Win64 --config Release

  👉🏻 Exibir licença e avisos jurídicos em inglês:
  .\$script:ToolName --license

  👉🏻 Exibir tradução não oficial em português brasileiro:
  .\$script:ToolName --license br

  👉🏻 Gerar IntelliSense do VS Code a partir da árvore de dependências do cbproj:
  .\$script:ToolName --generate-cpp-properties
  .\$script:ToolName -CP

  👉🏻 Informações humanas do projeto:
  .\$script:ToolName --project-info --project ".\MeuProjeto.cbproj"

  👉🏻 JSON para a extensão Builder Bridge BR:
  .\$script:ToolName --project-info --json --project ".\MeuProjeto.cbproj"

  👉🏻 Mostrar dependências:
  .\$script:ToolName --deps --project ".\MeuProjeto.cbproj"

📝 NOTAS 📝
  📝 Para Win32, o script respeita BCC_UseClassicCompiler do cbproj:
      true = BCC32 clássico | false = BCC32C/Clang | ausente = padrão do RAD/projeto.
  📝 Para outras plataformas, o compilador é escolhido pelo toolchain do próprio RAD Studio / .cbproj.
  📝 O script NÃO chama MSBuild Clean.
  📝 Remove-Item não usa a Lixeira: é a equivalência prática ao Shift+Delete.

================================================================================
🧰 Ambiente RAD Studio ℹ️🏷️

$(Show-ToolchainVersions -AsText)
================================================================================
"@

    Write-Host $helpText
}

function New-Options {
    return [PSCustomObject]@{
        Action = $null
        Project = $null

        # Platform/Config não possuem mais default artificial no rad-tools.
        # Sem parâmetros, o valor ativo é lido diretamente do .cbproj.
        Platform = $null
        Config = $null

        PlatformSpecified = $false
        ConfigSpecified = $false

        # Target de runtime não persistente (Build/Make/Clean).
        TargetSpecified = $false
        TargetPlatform = $null
        TargetConfig = $null

        # Define atomicamente Platform + Config ativas no cbproj.
        SetTargetSpecified = $false
        SetTargetPlatform = $null
        SetTargetConfig = $null

        # --platform / --config sem valor.
        PlatformQuery = $false
        ConfigQuery = $false

        # --platform= / --config= (explicitamente vazios).
        PlatformCurrentQuery = $false
        ConfigCurrentQuery = $false

        Verbose = $false
        Run = $false
        CodeFile = $null

        # Criação de novos itens a partir da extensão/CLI.
        NewItemKind = $null
        NewItemName = $null
        NewItemDirectory = $null
        NewItemVirtualFolder = $null
        NewVirtualFolder = $null

        # Reorganização virtual via drag-and-drop / CLI.
        MoveProjectItems = New-Object System.Collections.Generic.List[string]
        MoveVirtualFolders = New-Object System.Collections.Generic.List[string]
        MoveDestinationVirtualFolder = $null
        MoveDestinationProjectRoot = $false

        AddCodeFiles = New-Object System.Collections.Generic.List[string]
        GenerateDelphiHppFiles = New-Object System.Collections.Generic.List[string]
        RemoveCodeFiles = New-Object System.Collections.Generic.List[string]
        RemoveCodeFromBuildFiles = New-Object System.Collections.Generic.List[string]
        ShowDependencies = $false
        ProjectInfo = $false
        RadVersions = $false
        GenerateCppProperties = $false
        Json = $false
        LicenseRequested = $false
        LicenseLanguage = "en"
        Help = $false
        HadAnyArgument = $false
    }
}
function Set-PrimaryAction {
    param(
        [Parameter(Mandatory = $true)]$Options,
        [Parameter(Mandatory = $true)][string]$Action
    )

    if ($null -ne $Options.Action -and $Options.Action -ne $Action) {
        Throw-RadError "🚨Ações conflitantes⚠️: '$($Options.Action)' e '$Action'. Escolha apenas uma ação principal."
    }

    $Options.Action = $Action
}

function Set-NewItemRequest {
    param(
        [Parameter(Mandatory = $true)]$Options,
        [Parameter(Mandatory = $true)][string]$Kind,
        [Parameter(Mandatory = $true)][string]$Name
    )

    if (-not [string]::IsNullOrWhiteSpace($Options.NewItemKind)) {
        Throw-RadError "Apenas um item novo pode ser criado por chamada. Já solicitado: $($Options.NewItemKind)."
    }

    if (-not [string]::IsNullOrWhiteSpace($Options.NewVirtualFolder)) {
        Throw-RadError "--new-virtual-folder não pode ser combinado com criação de arquivo/Unit na mesma chamada."
    }

    $Options.NewItemKind = $Kind
    $Options.NewItemName = $Name
}

function Require-NextArgumentValue {
    param(
        [Parameter(Mandatory = $true)][object[]]$Arguments,
        [Parameter(Mandatory = $true)][int]$Index,
        [Parameter(Mandatory = $true)][string]$OptionName
    )

    $nextIndex = $Index + 1

    if ($nextIndex -ge $Arguments.Count) {
        Throw-RadError "⚠️⚠️ A opção '$OptionName' exige um valor."
    }

    return [PSCustomObject]@{
        Value = [string]$Arguments[$nextIndex]
        NextIndex = $nextIndex
    }
}


function Test-IsCommandLineOptionToken {
    param([AllowEmptyString()][string]$Value)

    if ([string]::IsNullOrWhiteSpace($Value)) {
        return $false
    }

    return (
        $Value.StartsWith("-") -or
        $Value.StartsWith("/")
    )
}

function Get-OptionalNextArgumentValue {
    param(
        [Parameter(Mandatory = $true)][object[]]$Arguments,
        [Parameter(Mandatory = $true)][int]$Index
    )

    $nextIndex = $Index + 1

    if ($nextIndex -ge $Arguments.Count) {
        return [PSCustomObject]@{
            HasValue = $false
            Value = $null
            NextIndex = $Index
        }
    }

    $nextValue = [string]$Arguments[$nextIndex]

    if (Test-IsCommandLineOptionToken -Value $nextValue) {
        return [PSCustomObject]@{
            HasValue = $false
            Value = $null
            NextIndex = $Index
        }
    }

    return [PSCustomObject]@{
        HasValue = $true
        Value = $nextValue
        NextIndex = $nextIndex
    }
}

function Parse-CommandLine {
    param([Parameter(Mandatory = $true)][AllowEmptyCollection()][object[]]$Arguments)

    $options = New-Options
    $options.HadAnyArgument = $Arguments.Count -gt 0

    $index = 0

    while ($index -lt $Arguments.Count) {
        $token = [string]$Arguments[$index]
        $lower = $token.ToLowerInvariant()

        if ($token -ceq "-C" -or $token -ceq "/C" -or $lower -eq "--clean-all" -or $lower -eq "/clean-all") {
            Set-PrimaryAction -Options $options -Action "CleanAll"
            $index++
            continue
        }

        if ($token -ceq "-c" -or $token -ceq "/c" -or $lower -eq "--clean" -or $lower -eq "/clean") {
            Set-PrimaryAction -Options $options -Action "Clean"
            $index++
            continue
        }

        if ($token -ceq "-B" -or $token -ceq "/B" -or $lower -eq "--build" -or $lower -eq "/build") {
            Set-PrimaryAction -Options $options -Action "Build"
            $index++
            continue
        }

        if ($token -ceq "-M" -or $token -ceq "/M" -or $lower -eq "--make" -or $lower -eq "/make") {
            Set-PrimaryAction -Options $options -Action "Make"
            $index++
            continue
        }

        if ($token -ceq "-V" -or $token -ceq "/V" -or $lower -eq "--verbose" -or $lower -eq "/verbose") {
            $options.Verbose = $true
            $index++
            continue
        }

        if ($token -ceq "-R" -or $token -ceq "/R" -or $lower -eq "--run" -or $lower -eq "/run") {
            $options.Run = $true
            $index++
            continue
        }

        if ($token -ceq "-D" -or $token -ceq "/D" -or $lower -eq "--deps" -or $lower -eq "/deps" -or $lower -eq "--dependencies") {
            $options.ShowDependencies = $true
            $index++
            continue
        }

        if ($lower -eq "--project-info" -or $lower -eq "/project-info") {
            $options.ProjectInfo = $true
            $index++
            continue
        }

        if ($lower -eq "--rad-versions" -or $lower -eq "/rad-versions") {
            $options.RadVersions = $true
            $index++
            continue
        }

        if (
            $token -ceq "-CP" -or
            $token -ceq "/CP" -or
            $lower -eq "--generate-cpp-properties" -or
            $lower -eq "/generate-cpp-properties" -or
            $lower -eq "--cpp-properties" -or
            $lower -eq "/cpp-properties"
        ) {
            $options.GenerateCppProperties = $true
            $index++
            continue
        }

        if ($lower -eq "--json" -or $lower -eq "/json") {
            $options.Json = $true
            $index++
            continue
        }

        if ($token -ceq "-h" -or $lower -eq "--help" -or $lower -eq "/help" -or $token -ceq "/?") {
            $options.Help = $true
            $index++
            continue
        }

        if ($lower -eq "--license=") {
            $options.LicenseRequested = $true
            $options.LicenseLanguage = "en"
            $index++
            continue
        }

        if ($lower.StartsWith("--license=")) {
            $options.LicenseRequested = $true
            $options.LicenseLanguage = Resolve-LicenseLanguage `
                -Language $token.Substring($token.IndexOf("=") + 1)

            $index++
            continue
        }

        if ($lower.StartsWith("--project=")) {
            $options.Project = $token.Substring($token.IndexOf("=") + 1)
            $index++
            continue
        }

        if ($lower -eq "--target" -or $lower -eq "/target") {
            if ($options.TargetSpecified) {
                Throw-RadError "--target pode ser informado apenas uma vez."
            }

            $platformValue = Require-NextArgumentValue `
                -Arguments $Arguments `
                -Index $index `
                -OptionName $token

            $configValue = Require-NextArgumentValue `
                -Arguments $Arguments `
                -Index $platformValue.NextIndex `
                -OptionName "$token <platform>"

            $options.TargetSpecified = $true
            $options.TargetPlatform = $platformValue.Value
            $options.TargetConfig = $configValue.Value
            $index = $configValue.NextIndex + 1
            continue
        }

        if ($lower -eq "--set-target" -or $lower -eq "/set-target") {
            if ($options.SetTargetSpecified) {
                Throw-RadError "--set-target pode ser informado apenas uma vez."
            }

            $platformValue = Require-NextArgumentValue `
                -Arguments $Arguments `
                -Index $index `
                -OptionName $token

            $configValue = Require-NextArgumentValue `
                -Arguments $Arguments `
                -Index $platformValue.NextIndex `
                -OptionName "$token <platform>"

            $options.SetTargetSpecified = $true
            $options.SetTargetPlatform = $platformValue.Value
            $options.SetTargetConfig = $configValue.Value
            $index = $configValue.NextIndex + 1
            continue
        }

        # --platform= significa: consulte apenas a Platform ativa.
        if ($lower -eq "--platform=") {
            $options.PlatformSpecified = $true
            $options.PlatformCurrentQuery = $true
            $index++
            continue
        }

        if ($lower.StartsWith("--platform=")) {
            $options.PlatformSpecified = $true
            $options.Platform = $token.Substring($token.IndexOf("=") + 1)
            $index++
            continue
        }

        # --config= significa: consulte apenas a Config ativa.
        if ($lower -eq "--config=") {
            $options.ConfigSpecified = $true
            $options.ConfigCurrentQuery = $true
            $index++
            continue
        }

        if ($lower.StartsWith("--config=")) {
            $options.ConfigSpecified = $true
            $options.Config = $token.Substring($token.IndexOf("=") + 1)
            $index++
            continue
        }

        if ($lower.StartsWith("--code-file=")) {
            if ($null -ne $options.CodeFile) {
                Throw-RadError "--code-file pode ser informado apenas uma vez."
            }

            $options.CodeFile = $token.Substring($token.IndexOf("=") + 1)
            $index++
            continue
        }

        if ($lower.StartsWith("--add-code-file=")) {
            $options.AddCodeFiles.Add($token.Substring($token.IndexOf("=") + 1))
            $index++
            continue
        }

        if ($lower.StartsWith("--generate-delphi-hpp=")) {
            $options.GenerateDelphiHppFiles.Add(
                $token.Substring($token.IndexOf("=") + 1)
            )
            $index++
            continue
        }

        if ($lower.StartsWith("--remove-code-file=")) {
            $options.RemoveCodeFiles.Add($token.Substring($token.IndexOf("=") + 1))
            $index++
            continue
        }

        if ($lower.StartsWith("--remove-code-from-build=")) {
            $options.RemoveCodeFromBuildFiles.Add($token.Substring($token.IndexOf("=") + 1))
            $index++
            continue
        }

        if ($lower -eq "--new-cpp-unit" -or $lower -eq "/new-cpp-unit") {
            $value = Require-NextArgumentValue -Arguments $Arguments -Index $index -OptionName $token
            Set-NewItemRequest -Options $options -Kind "CppUnit" -Name $value.Value
            $index = $value.NextIndex + 1
            continue
        }

        if ($lower -eq "--new-cpp-file" -or $lower -eq "/new-cpp-file") {
            $value = Require-NextArgumentValue -Arguments $Arguments -Index $index -OptionName $token
            Set-NewItemRequest -Options $options -Kind "CppFile" -Name $value.Value
            $index = $value.NextIndex + 1
            continue
        }

        if ($lower -eq "--new-header-file" -or $lower -eq "/new-header-file") {
            $value = Require-NextArgumentValue -Arguments $Arguments -Index $index -OptionName $token
            Set-NewItemRequest -Options $options -Kind "HeaderFile" -Name $value.Value
            $index = $value.NextIndex + 1
            continue
        }

        if ($lower -eq "--new-delphi-unit" -or $lower -eq "/new-delphi-unit") {
            $value = Require-NextArgumentValue -Arguments $Arguments -Index $index -OptionName $token
            Set-NewItemRequest -Options $options -Kind "DelphiUnit" -Name $value.Value
            $index = $value.NextIndex + 1
            continue
        }

        if ($lower -eq "--new-virtual-folder" -or $lower -eq "/new-virtual-folder") {
            if (-not [string]::IsNullOrWhiteSpace($options.NewItemKind)) {
                Throw-RadError "--new-virtual-folder não pode ser combinado com criação de arquivo/Unit na mesma chamada."
            }
            if (-not [string]::IsNullOrWhiteSpace($options.NewVirtualFolder)) {
                Throw-RadError "--new-virtual-folder pode ser informado apenas uma vez."
            }
            $value = Require-NextArgumentValue -Arguments $Arguments -Index $index -OptionName $token
            $options.NewVirtualFolder = $value.Value
            $index = $value.NextIndex + 1
            continue
        }

        if ($lower -eq "--new-item-directory" -or $lower -eq "/new-item-directory") {
            $value = Require-NextArgumentValue -Arguments $Arguments -Index $index -OptionName $token
            $options.NewItemDirectory = $value.Value
            $index = $value.NextIndex + 1
            continue
        }

        if ($lower -eq "--virtual-folder" -or $lower -eq "/virtual-folder") {
            $value = Require-NextArgumentValue -Arguments $Arguments -Index $index -OptionName $token
            $options.NewItemVirtualFolder = $value.Value
            $index = $value.NextIndex + 1
            continue
        }

        if ($lower -eq "--move-project-item" -or $lower -eq "/move-project-item") {
            $value = Require-NextArgumentValue -Arguments $Arguments -Index $index -OptionName $token
            $options.MoveProjectItems.Add($value.Value)
            $index = $value.NextIndex + 1
            continue
        }

        if ($lower -eq "--move-virtual-folder" -or $lower -eq "/move-virtual-folder") {
            $value = Require-NextArgumentValue -Arguments $Arguments -Index $index -OptionName $token
            $options.MoveVirtualFolders.Add($value.Value)
            $index = $value.NextIndex + 1
            continue
        }

        if ($lower -eq "--to-virtual-folder" -or $lower -eq "/to-virtual-folder") {
            if ($options.MoveDestinationProjectRoot) {
                Throw-RadError "--to-virtual-folder e --to-project-root são mutuamente exclusivos."
            }

            $value = Require-NextArgumentValue -Arguments $Arguments -Index $index -OptionName $token
            $options.MoveDestinationVirtualFolder = $value.Value
            $index = $value.NextIndex + 1
            continue
        }

        if ($lower -eq "--to-project-root" -or $lower -eq "/to-project-root") {
            if (-not [string]::IsNullOrWhiteSpace($options.MoveDestinationVirtualFolder)) {
                Throw-RadError "--to-project-root e --to-virtual-folder são mutuamente exclusivos."
            }

            $options.MoveDestinationProjectRoot = $true
            $index++
            continue
        }

        if ($lower -eq "--license" -or $lower -eq "/license") {
            $options.LicenseRequested = $true

            $value = Get-OptionalNextArgumentValue `
                -Arguments $Arguments `
                -Index $index

            if ($value.HasValue) {
                $options.LicenseLanguage = Resolve-LicenseLanguage `
                    -Language $value.Value

                $index = $value.NextIndex + 1
            }
            else {
                $options.LicenseLanguage = "en"
                $index++
            }

            continue
        }

        if ($token -ceq "-Pj" -or $token -ceq "/Pj" -or $lower -eq "--project" -or $lower -eq "/project") {
            $value = Require-NextArgumentValue -Arguments $Arguments -Index $index -OptionName $token
            $options.Project = $value.Value
            $index = $value.NextIndex + 1
            continue
        }

        # Platform e Config aceitam valor OPCIONAL.
        if ($token -ceq "-P" -or $token -ceq "/P" -or $lower -eq "--platform" -or $lower -eq "/platform") {
            $options.PlatformSpecified = $true
            $value = Get-OptionalNextArgumentValue -Arguments $Arguments -Index $index

            if ($value.HasValue) {
                $options.Platform = $value.Value
                $index = $value.NextIndex + 1
            }
            else {
                $options.PlatformQuery = $true
                $index++
            }

            continue
        }

        if ($token -ceq "-G" -or $token -ceq "/G" -or $lower -eq "--config" -or $lower -eq "/config") {
            $options.ConfigSpecified = $true
            $value = Get-OptionalNextArgumentValue -Arguments $Arguments -Index $index

            if ($value.HasValue) {
                $options.Config = $value.Value
                $index = $value.NextIndex + 1
            }
            else {
                $options.ConfigQuery = $true
                $index++
            }

            continue
        }

        if ($token -ceq "-F" -or $token -ceq "/F" -or $lower -eq "--code-file" -or $lower -eq "/code-file") {
            if ($null -ne $options.CodeFile) {
                Throw-RadError "--code-file pode ser informado apenas uma vez."
            }

            $value = Require-NextArgumentValue -Arguments $Arguments -Index $index -OptionName $token
            $options.CodeFile = $value.Value
            $index = $value.NextIndex + 1
            continue
        }

        if ($token -ceq "-A" -or $token -ceq "/A" -or $lower -eq "--add-code-file" -or $lower -eq "/add-code-file") {
            $value = Require-NextArgumentValue -Arguments $Arguments -Index $index -OptionName $token
            $options.AddCodeFiles.Add($value.Value)
            $index = $value.NextIndex + 1
            continue
        }

        if (
            $token -ceq "-DH" -or
            $token -ceq "/DH" -or
            $lower -eq "--generate-delphi-hpp" -or
            $lower -eq "/generate-delphi-hpp"
        ) {
            $value = Require-NextArgumentValue `
                -Arguments $Arguments `
                -Index $index `
                -OptionName $token

            $options.GenerateDelphiHppFiles.Add($value.Value)
            $index = $value.NextIndex + 1
            continue
        }

        if ($token -ceq "-RC" -or $token -ceq "/RC" -or $lower -eq "--remove-code-file" -or $lower -eq "/remove-code-file") {
            $value = Require-NextArgumentValue -Arguments $Arguments -Index $index -OptionName $token
            $options.RemoveCodeFiles.Add($value.Value)
            $index = $value.NextIndex + 1
            continue
        }

        if ($token -ceq "-RB" -or $token -ceq "/RB" -or $lower -eq "--remove-code-from-build" -or $lower -eq "/remove-code-from-build") {
            $value = Require-NextArgumentValue -Arguments $Arguments -Index $index -OptionName $token
            $options.RemoveCodeFromBuildFiles.Add($value.Value)
            $index = $value.NextIndex + 1
            continue
        }

        Throw-RadError "🚫🚫 Parâmetro desconhecido: $token"
    }

    if ($null -ne $options.CodeFile) {
        Set-PrimaryAction -Options $options -Action "CodeFile"
    }

    if ($options.Run -and $options.Action -ne "Make" -and $options.Action -ne "Build") {
        Throw-RadError "--run só pode ser usado junto com --make ou --build."
    }

    return $options
}
function Get-RelativePathCompat {
    param(
        [Parameter(Mandatory = $true)][string]$BasePath,
        [Parameter(Mandatory = $true)][string]$TargetPath
    )

    $baseFull = [System.IO.Path]::GetFullPath($BasePath).TrimEnd("\") + "\"
    $targetFull = [System.IO.Path]::GetFullPath($TargetPath)

    $baseUri = New-Object System.Uri($baseFull)
    $targetUri = New-Object System.Uri($targetFull)

    return [System.Uri]::UnescapeDataString(
        $baseUri.MakeRelativeUri($targetUri).ToString()
    ).Replace("/", "\")
}

function Test-IsIgnoredDirectory {
    param(
        [Parameter(Mandatory = $true)][string]$BasePath,
        [Parameter(Mandatory = $true)][string]$Path
    )

    try {
        $relative = Get-RelativePathCompat -BasePath $BasePath -TargetPath $Path
    }
    catch {
        return $false
    }

    return $relative -match '(^|\\)(\.git|\.svn|\.hg|\.vs|node_modules|__history|__recovery)(\\|$)'
}

function Get-CbprojCandidates {
    param([Parameter(Mandatory = $true)][string]$Root)

    if (-not (Test-Path -LiteralPath $Root -PathType Container)) {
        return @()
    }

    $direct = @(
        Get-ChildItem -LiteralPath $Root -Filter "*.cbproj" -File -ErrorAction SilentlyContinue
    )

    if ($direct.Count -gt 0) {
        return $direct
    }

    return @(
        Get-ChildItem -LiteralPath $Root -Filter "*.cbproj" -File -Recurse -ErrorAction SilentlyContinue |
            Where-Object {
                -not (Test-IsIgnoredDirectory -BasePath $Root -Path $_.DirectoryName)
            }
    )
}


function Get-RadDotEnvSearchRoots {
    param(
        [string]$ExplicitProject
    )

    $roots = New-Object System.Collections.Generic.List[string]

    function Add-Root {
        param([AllowEmptyString()][string]$Path)

        if ([string]::IsNullOrWhiteSpace($Path)) {
            return
        }

        try {
            $full = [System.IO.Path]::GetFullPath($Path)
        }
        catch {
            return
        }

        if (-not (Test-Path -LiteralPath $full -PathType Container)) {
            return
        }

        if (-not ($roots -icontains $full)) {
            $roots.Add($full)
        }
    }

    # 1. Pasta em que o comando/task está sendo executado.
    Add-Root -Path (Get-Location).Path

    # 2. Workspace atual informado pelo VS Code.
    if (-not [string]::IsNullOrWhiteSpace($env:VSCODE_CWD)) {
        Add-Root -Path $env:VSCODE_CWD
    }

    # 3. Se o script vive em .vscode, considera a raiz logo acima.
    if (-not [string]::IsNullOrWhiteSpace($PSScriptRoot)) {
        try {
            $scriptDirectory = [System.IO.Path]::GetFullPath($PSScriptRoot)

            if ((Split-Path -Leaf $scriptDirectory) -ieq ".vscode") {
                Add-Root -Path (Split-Path -Parent $scriptDirectory)
            }
            else {
                Add-Root -Path $scriptDirectory
            }
        }
        catch {
        }
    }

    # 4. Projeto explicitamente informado.
    if (-not [string]::IsNullOrWhiteSpace($ExplicitProject)) {
        try {
            $projectCandidate = if (
                [System.IO.Path]::IsPathRooted($ExplicitProject)
            ) {
                [System.IO.Path]::GetFullPath($ExplicitProject)
            }
            else {
                [System.IO.Path]::GetFullPath(
                    (Join-Path (Get-Location).Path $ExplicitProject)
                )
            }

            Add-Root -Path (Split-Path -Parent $projectCandidate)
        }
        catch {
        }
    }

    # Para execução iniciada dentro de uma subpasta de um groupproj/workspace,
    # também percorre os pais dos roots já encontrados.
    foreach ($root in @($roots.ToArray())) {
        $cursor = $root

        while (-not [string]::IsNullOrWhiteSpace($cursor)) {
            Add-Root -Path $cursor

            $parent = Split-Path -Parent $cursor

            if (
                [string]::IsNullOrWhiteSpace($parent) -or
                $parent -eq $cursor
            ) {
                break
            }

            $cursor = $parent
        }
    }

    return $roots.ToArray()
}

function Find-RadDotEnv {
    param(
        [string]$ExplicitProject
    )

    foreach ($root in @(
        Get-RadDotEnvSearchRoots -ExplicitProject $ExplicitProject
    )) {
        $candidate = Join-Path $root ".env"

        if (Test-Path -LiteralPath $candidate -PathType Leaf) {
            return [System.IO.Path]::GetFullPath($candidate)
        }
    }

    return $null
}

function ConvertFrom-RadDotEnvValue {
    param(
        [AllowEmptyString()][string]$RawValue
    )

    if ($null -eq $RawValue) {
        return ""
    }

    $value = $RawValue.Trim()

    if ($value.Length -ge 2) {
        if (
            ($value.StartsWith('"') -and $value.EndsWith('"')) -or
            ($value.StartsWith("'") -and $value.EndsWith("'"))
        ) {
            $quote = $value.Substring(0, 1)
            $value = $value.Substring(1, $value.Length - 2)

            if ($quote -eq '"') {
                $value = $value.Replace('\n', "`n")
                $value = $value.Replace('\r', "`r")
                $value = $value.Replace('\t', "`t")
                $value = $value.Replace('\"', '"')
                $value = $value.Replace('\\', '\')
            }
        }
        else {
            # Comentário inline somente quando # vem precedido por espaço.
            $value = [regex]::Replace(
                $value,
                '\s+#.*$',
                ''
            ).TrimEnd()
        }
    }

    # ${VAR} usa o ambiente de Process atual. Isso permite referenciar:
    # - variáveis do Windows;
    # - overrides vindos do VS Code;
    # - valores declarados anteriormente no próprio .env.
    $value = [regex]::Replace(
        $value,
        '\$\{([A-Za-z_][A-Za-z0-9_]*)\}',
        {
            param($match)

            $replacement = [Environment]::GetEnvironmentVariable(
                $match.Groups[1].Value,
                [EnvironmentVariableTarget]::Process
            )

            if ($null -eq $replacement) {
                return ""
            }

            return $replacement
        }
    )

    return $value
}

function Resolve-RadDotEnvRelativePath {
    param(
        [Parameter(Mandatory = $true)][string]$Name,
        [AllowEmptyString()][string]$Value,
        [Parameter(Mandatory = $true)][string]$DotEnvDirectory
    )

    if ([string]::IsNullOrWhiteSpace($Value)) {
        return $Value
    }

    if (
        $Name -inotmatch '^(RAD_CBPROJ|RAD_GROUPPROJ|RAD_BDS)$'
    ) {
        return $Value
    }

    $trimmed = $Value.Trim().Trim('"')

    if ([System.IO.Path]::IsPathRooted($trimmed)) {
        try {
            return [System.IO.Path]::GetFullPath($trimmed)
        }
        catch {
            return $Value
        }
    }

    try {
        return [System.IO.Path]::GetFullPath(
            (Join-Path $DotEnvDirectory $trimmed)
        )
    }
    catch {
        return $Value
    }
}

function Import-RadDotEnv {
    param(
        [string]$ExplicitProject,
        [switch]$Quiet
    )

    $dotEnvPath = Find-RadDotEnv `
        -ExplicitProject $ExplicitProject

    if ([string]::IsNullOrWhiteSpace($dotEnvPath)) {
        return $null
    }

    $dotEnvDirectory = Split-Path -Parent $dotEnvPath
    $loadedNames = New-Object System.Collections.Generic.List[string]

    foreach ($rawLine in @(
        Get-Content -LiteralPath $dotEnvPath -ErrorAction Stop
    )) {
        $line = [string]$rawLine

        if (
            [string]::IsNullOrWhiteSpace($line) -or
            $line.TrimStart().StartsWith("#")
        ) {
            continue
        }

        $match = [regex]::Match(
            $line,
            '^\s*(?:export\s+)?(?<name>[A-Za-z_][A-Za-z0-9_]*)\s*=\s*(?<value>.*)$'
        )

        if (-not $match.Success) {
            Write-RadWarn (
                ".env: linha ignorada por sintaxe inválida: {0}" -f `
                $line
            )
            continue
        }

        $name = $match.Groups["name"].Value
        $value = ConvertFrom-RadDotEnvValue `
            -RawValue $match.Groups["value"].Value

        $value = Resolve-RadDotEnvRelativePath `
            -Name $name `
            -Value $value `
            -DotEnvDirectory $dotEnvDirectory

        # Escopo PROCESS proposital:
        # não altera Windows/User permanentemente.
        [Environment]::SetEnvironmentVariable(
            $name,
            $value,
            [EnvironmentVariableTarget]::Process
        )

        if (-not ($loadedNames -icontains $name)) {
            $loadedNames.Add($name)
        }
    }

    # Usado para resolver RAD_CBPROJ relativo vindo de outras fontes também.
    [Environment]::SetEnvironmentVariable(
        "RAD_WORKSPACE_ROOT",
        $dotEnvDirectory,
        [EnvironmentVariableTarget]::Process
    )

    if (-not $Quiet) {
        Write-RadInfo ".env      : $dotEnvPath"
        Write-RadInfo (
            ".env vars : {0} variável(is) carregada(s) com prioridade máxima de ambiente" -f `
            $loadedNames.Count
        )
    }

    # Não imprime valores: .env também pode conter segredos de outras ferramentas.
    return [PSCustomObject]@{
        Path = $dotEnvPath
        Directory = $dotEnvDirectory
        Variables = $loadedNames.ToArray()
    }
}

function Get-RadWorkspaceRootFromEnvironment {
    # O .env carregado pelo rad-tools ganha prioridade.
    if (
        -not [string]::IsNullOrWhiteSpace($env:RAD_WORKSPACE_ROOT) -and
        (Test-Path -LiteralPath $env:RAD_WORKSPACE_ROOT -PathType Container)
    ) {
        return [System.IO.Path]::GetFullPath($env:RAD_WORKSPACE_ROOT)
    }

    # Um groupproj configurado na sessão também identifica a raiz.
    if (-not [string]::IsNullOrWhiteSpace($env:RAD_GROUPPROJ)) {
        try {
            $groupPath = if (
                [System.IO.Path]::IsPathRooted($env:RAD_GROUPPROJ)
            ) {
                [System.IO.Path]::GetFullPath($env:RAD_GROUPPROJ)
            }
            else {
                [System.IO.Path]::GetFullPath(
                    (Join-Path (Get-Location).Path $env:RAD_GROUPPROJ)
                )
            }

            return Split-Path -Parent $groupPath
        }
        catch {
        }
    }

    if (
        -not [string]::IsNullOrWhiteSpace($env:VSCODE_CWD) -and
        (Test-Path -LiteralPath $env:VSCODE_CWD -PathType Container)
    ) {
        return [System.IO.Path]::GetFullPath($env:VSCODE_CWD)
    }

    return (Get-Location).Path
}

function Resolve-RadEnvironmentFilePath {
    param(
        [Parameter(Mandatory = $true)][string]$Value
    )

    if ([System.IO.Path]::IsPathRooted($Value)) {
        return [System.IO.Path]::GetFullPath($Value)
    }

    $workspaceRoot = Get-RadWorkspaceRootFromEnvironment

    return [System.IO.Path]::GetFullPath(
        (Join-Path $workspaceRoot $Value)
    )
}

function Resolve-ProjectPath {
    param([string]$ExplicitProject)

    if (-not [string]::IsNullOrWhiteSpace($ExplicitProject)) {
        $candidate = $ExplicitProject

        if (-not [System.IO.Path]::IsPathRooted($candidate)) {
            $candidate = Join-Path (Get-Location).Path $candidate
        }

        if (-not (Test-Path -LiteralPath $candidate -PathType Leaf)) {
            Throw-RadError "O projeto informado não existe: $candidate"
        }

        if ([System.IO.Path]::GetExtension($candidate) -ine ".cbproj") {
            Throw-RadError "--project precisa apontar para um arquivo .cbproj: $candidate"
        }

        return (Resolve-Path -LiteralPath $candidate).Path
    }

    # Projeto selecionado pela sessão do VS Code / extensão companion.
    # --project explícito sempre tem prioridade.
    if (-not [string]::IsNullOrWhiteSpace($env:RAD_CBPROJ)) {
        $sessionProject = Resolve-RadEnvironmentFilePath `
            -Value $env:RAD_CBPROJ

        if (
            (Test-Path -LiteralPath $sessionProject -PathType Leaf) -and
            [System.IO.Path]::GetExtension($sessionProject) -ieq ".cbproj"
        ) {
            return (Resolve-Path -LiteralPath $sessionProject).Path
        }

        Write-RadWarn (
            "RAD_CBPROJ aponta para um projeto inválido e será ignorado: {0}" -f `
            $sessionProject
        )
    }

    $roots = New-Object System.Collections.Generic.List[string]

    $current = (Get-Location).Path
    $roots.Add($current)

    if (-not [string]::IsNullOrWhiteSpace($env:VSCODE_CWD) -and (Test-Path -LiteralPath $env:VSCODE_CWD -PathType Container)) {
        $roots.Add((Resolve-Path -LiteralPath $env:VSCODE_CWD).Path)
    }

    if (-not [string]::IsNullOrWhiteSpace($PSScriptRoot)) {
        $scriptDirectory = (Resolve-Path -LiteralPath $PSScriptRoot).Path

        if ((Split-Path -Leaf $scriptDirectory) -ieq ".vscode") {
            $roots.Add((Split-Path -Parent $scriptDirectory))
        }
        else {
            $roots.Add($scriptDirectory)
        }
    }

    $uniqueRoots = @($roots | Select-Object -Unique)

    foreach ($root in $uniqueRoots) {
        $projects = @(Get-CbprojCandidates -Root $root)

        if ($projects.Count -eq 1) {
            return $projects[0].FullName
        }

        if ($projects.Count -gt 1) {
            $directProjects = @(
                $projects | Where-Object {
                    $_.DirectoryName.TrimEnd("\") -ieq $root.TrimEnd("\")
                }
            )

            if ($directProjects.Count -eq 1) {
                return $directProjects[0].FullName
            }

            $list = ($projects | ForEach-Object { "  - " + $_.FullName }) -join [Environment]::NewLine

            Throw-RadError @"
⚠️⚠️ Mais de um .cbproj foi encontrado à partir de ⚠️⚠️:
  $root

Não vou escolher no chute! Use --project:
$list
"@
        }
    }

    $directory = Get-Item -LiteralPath $current

    while ($null -ne $directory) {
        $direct = @(
            Get-ChildItem -LiteralPath $directory.FullName -Filter "*.cbproj" -File -ErrorAction SilentlyContinue
        )

        if ($direct.Count -eq 1) {
            return $direct[0].FullName
        }

        if ($direct.Count -gt 1) {
            Throw-RadError "⚠️ Mais de um .cbproj encontrado em '$($directory.FullName)'. Use --project."
        }

        $directory = $directory.Parent
    }

    Throw-RadError @"
Nenhum .cbproj foi localizado à partir da sessão atual/VS Code.
Use explicitamente:
  --project "C:\caminho\Projeto.cbproj"
"@
}

function Load-ProjectXml {
    param([Parameter(Mandatory = $true)][string]$ProjectPath)

    $document = New-Object System.Xml.XmlDocument
    $document.PreserveWhitespace = $true
    $document.Load($ProjectPath)

    return $document
}

function Get-ConfiguredPlatforms {
    param([Parameter(Mandatory = $true)][System.Xml.XmlDocument]$Document)

    $result = New-Object System.Collections.Generic.List[string]

    foreach ($node in @(
        $Document.SelectNodes("//*[local-name()='Platforms']/*[local-name()='Platform'][@value]")
    )) {
        $value = $node.GetAttribute("value").Trim()
        $enabled = $node.InnerText.Trim()

        if (
            -not [string]::IsNullOrWhiteSpace($value) -and
            ([string]::IsNullOrWhiteSpace($enabled) -or $enabled -ieq "True") -and
            -not ($result -icontains $value)
        ) {
            $result.Add($value)
        }
    }

    # Fallback para projetos que não possuam a seção Platforms.
    foreach ($node in @(
        $Document.SelectNodes("/*[local-name()='Project']/*[local-name()='PropertyGroup'][@Condition]")
    )) {
        $condition = $node.GetAttribute("Condition")

        foreach ($match in [regex]::Matches(
            $condition,
            '\$\(Platform\)''?\s*==\s*''([^'']+)''',
            [System.Text.RegularExpressions.RegexOptions]::IgnoreCase
        )) {
            $value = $match.Groups[1].Value

            if (-not ($result -icontains $value)) {
                $result.Add($value)
            }
        }

        foreach ($match in [regex]::Matches(
            $condition,
            "Cfg_\d+_([A-Za-z0-9_]+)"
        )) {
            $value = $match.Groups[1].Value

            if (-not ($result -icontains $value)) {
                $result.Add($value)
            }
        }
    }

    $selected = Get-SelectedProjectPlatform -Document $Document

    if (
        -not [string]::IsNullOrWhiteSpace($selected) -and
        -not ($result -icontains $selected)
    ) {
        $result.Insert(0, $selected)
    }

    return $result.ToArray()
}

function Get-BuildConfigurationDefinitions {
    param([Parameter(Mandatory = $true)][System.Xml.XmlDocument]$Document)

    $result = New-Object System.Collections.Generic.List[object]

    foreach ($node in @(
        $Document.SelectNodes("//*[local-name()='BuildConfiguration'][@Include]")
    )) {
        $name = $node.GetAttribute("Include").Trim()

        if (
            [string]::IsNullOrWhiteSpace($name) -or
            $name -ieq "Base"
        ) {
            continue
        }

        $keyNode = $node.SelectSingleNode("./*[local-name()='Key']")
        $key = if ($null -ne $keyNode) { $keyNode.InnerText.Trim() } else { $null }

        $result.Add([PSCustomObject]@{
            Name = $name
            Key = $key
        })
    }

    return $result.ToArray()
}

function Get-ConfiguredBuildConfigurations {
    param([Parameter(Mandatory = $true)][System.Xml.XmlDocument]$Document)

    return @(
        Get-BuildConfigurationDefinitions -Document $Document |
            Select-Object -ExpandProperty Name
    )
}

function Get-SelectedProjectPlatform {
    param([Parameter(Mandatory = $true)][System.Xml.XmlDocument]$Document)

    $node = $Document.SelectSingleNode(
        "/*[local-name()='Project']/*[local-name()='PropertyGroup'][not(@Condition)][1]/*[local-name()='Platform']"
    )

    if ($null -ne $node -and -not [string]::IsNullOrWhiteSpace($node.InnerText)) {
        return $node.InnerText.Trim()
    }

    foreach ($candidate in @(
        $Document.SelectNodes("/*[local-name()='Project']/*[local-name()='PropertyGroup']/*[local-name()='Platform']")
    )) {
        $value = $candidate.InnerText.Trim()

        if (
            -not [string]::IsNullOrWhiteSpace($value) -and
            $value -notmatch '\$\('
        ) {
            return $value
        }
    }

    return $null
}

function Get-SelectedProjectConfig {
    param([Parameter(Mandatory = $true)][System.Xml.XmlDocument]$Document)

    $node = $Document.SelectSingleNode(
        "/*[local-name()='Project']/*[local-name()='PropertyGroup'][not(@Condition)][1]/*[local-name()='Config']"
    )

    if ($null -ne $node -and -not [string]::IsNullOrWhiteSpace($node.InnerText)) {
        return $node.InnerText.Trim()
    }

    foreach ($candidate in @(
        $Document.SelectNodes("/*[local-name()='Project']/*[local-name()='PropertyGroup']/*[local-name()='Config']")
    )) {
        $value = $candidate.InnerText.Trim()

        if (
            -not [string]::IsNullOrWhiteSpace($value) -and
            $value -notmatch '\$\('
        ) {
            return $value
        }
    }

    return $null
}

function Get-DefaultPlatform {
    param(
        [Parameter(Mandatory = $true)][System.Xml.XmlDocument]$Document,
        [string[]]$ConfiguredPlatforms
    )

    $selected = Get-SelectedProjectPlatform -Document $Document

    if (-not [string]::IsNullOrWhiteSpace($selected)) {
        return $selected
    }

    if ($null -ne $ConfiguredPlatforms -and $ConfiguredPlatforms.Count -gt 0) {
        return $ConfiguredPlatforms[0]
    }

    return $null
}

function Get-DefaultBuildConfiguration {
    param(
        [Parameter(Mandatory = $true)][System.Xml.XmlDocument]$Document,
        [string[]]$ConfiguredConfigurations
    )

    $selected = Get-SelectedProjectConfig -Document $Document

    if (-not [string]::IsNullOrWhiteSpace($selected)) {
        return $selected
    }

    if ($null -ne $ConfiguredConfigurations -and $ConfiguredConfigurations.Count -gt 0) {
        return $ConfiguredConfigurations[0]
    }

    return $null
}

function Resolve-Platform {
    param(
        [Parameter(Mandatory = $true)][System.Xml.XmlDocument]$Document,
        [string]$RequestedPlatform
    )

    $configured = @(Get-ConfiguredPlatforms -Document $Document)

    if ($configured.Count -eq 0) {
        Throw-RadError "Não consegui localizar plataformas configuradas no .cbproj."
    }

    if ([string]::IsNullOrWhiteSpace($RequestedPlatform)) {
        # Inicializa explicitamente para compatibilidade com Set-StrictMode, inclusive
        # quando Get-DefaultPlatform não produz saída e o resultado efetivo é $null.
        $default = $null
        $default = Get-DefaultPlatform -Document $Document -ConfiguredPlatforms $configured

        if ([string]::IsNullOrWhiteSpace($default)) {
            Throw-RadError "O projeto não possui plataforma ativa detectável."
        }

        return $default
    }

    $match = $configured |
        Where-Object { $_ -ieq $RequestedPlatform } |
        Select-Object -First 1

    if ($null -eq $match) {
        Throw-RadError @"
A plataforma '$RequestedPlatform' não existe/não está habilitada no cbproj.
Plataformas encontradas:
  $($configured -join ", ")
"@
    }

    # Retorna exatamente o case registrado no .cbproj.
    return $match
}

function Get-PlatformConfigMatrix {
    param([Parameter(Mandatory = $true)][System.Xml.XmlDocument]$Document)

    $platforms = @(Get-ConfiguredPlatforms -Document $Document)
    $definitions = @(Get-BuildConfigurationDefinitions -Document $Document)
    $propertyGroups = @(
        $Document.SelectNodes("/*[local-name()='Project']/*[local-name()='PropertyGroup'][@Condition]")
    )

    $rows = New-Object System.Collections.Generic.List[object]

    foreach ($definition in $definitions) {
        $specificPlatforms = New-Object System.Collections.Generic.List[string]

        if (-not [string]::IsNullOrWhiteSpace($definition.Key)) {
            $configNeedle = '$(' + $definition.Key + ')'

            foreach ($platform in $platforms) {
                $platformNeedle = "'`$(Platform)'=='" + $platform + "'"

                $hasSpecificGroup = $false

                foreach ($group in $propertyGroups) {
                    $condition = $group.GetAttribute("Condition")

                    if (
                        $condition.IndexOf($platformNeedle, [System.StringComparison]::OrdinalIgnoreCase) -ge 0 -and
                        $condition.IndexOf($configNeedle, [System.StringComparison]::OrdinalIgnoreCase) -ge 0
                    ) {
                        $hasSpecificGroup = $true
                        break
                    }
                }

                if ($hasSpecificGroup) {
                    $specificPlatforms.Add($platform)
                }
            }
        }

        # Configuração sem grupos platform-specific: considera todas as plataformas.
        $effectivePlatforms = if ($specificPlatforms.Count -gt 0) {
            #@($specificPlatforms)
            $specificPlatforms.ToArray()
        }
        else {
            $platforms
        }

        foreach ($platform in $effectivePlatforms) {
            $rows.Add([PSCustomObject]@{
                Platform = $platform
                Config = $definition.Name
            })
        }
    }

    #return @($rows)
    return $rows.ToArray()
}

function Resolve-BuildConfiguration {
    param(
        [Parameter(Mandatory = $true)][System.Xml.XmlDocument]$Document,
        [string]$RequestedConfig,
        [string]$Platform
    )

    $configured = @(Get-ConfiguredBuildConfigurations -Document $Document)

    if ($configured.Count -eq 0) {
        if ([string]::IsNullOrWhiteSpace($RequestedConfig)) {
            Throw-RadError "Nenhuma Build Configuration foi encontrada no .cbproj."
        }

        return $RequestedConfig
    }

    if ([string]::IsNullOrWhiteSpace($RequestedConfig)) {
        $RequestedConfig = Get-DefaultBuildConfiguration `
            -Document $Document `
            -ConfiguredConfigurations $configured
    }

    $match = $configured |
        Where-Object { $_ -ieq $RequestedConfig } |
        Select-Object -First 1

    if ($null -eq $match) {
        Throw-RadError "Configuração '$RequestedConfig' não encontrada. Disponíveis: $($configured -join ', ')"
    }

    if (-not [string]::IsNullOrWhiteSpace($Platform)) {
        $canonicalPlatform = Resolve-Platform -Document $Document -RequestedPlatform $Platform
        $matrix = @(Get-PlatformConfigMatrix -Document $Document)

        $valid = $matrix |
            Where-Object {
                $_.Platform -ieq $canonicalPlatform -and
                $_.Config -ieq $match
            } |
            Select-Object -First 1

        if ($null -eq $valid) {
            $available = @(
                $matrix |
                    Where-Object { $_.Platform -ieq $canonicalPlatform } |
                    Select-Object -ExpandProperty Config
            )

            Throw-RadError @"
A configuração '$match' não está disponível para a plataforma '$canonicalPlatform'.
Configurações válidas para essa plataforma:
  $($available -join ", ")
"@
        }
    }

    return $match
}

function Set-SelectedProjectPlatform {
    param(
        [Parameter(Mandatory = $true)][System.Xml.XmlDocument]$Document,
        [Parameter(Mandatory = $true)][string]$Platform
    )

    $canonical = Resolve-Platform -Document $Document -RequestedPlatform $Platform

    $node = $Document.SelectSingleNode(
        "/*[local-name()='Project']/*[local-name()='PropertyGroup'][not(@Condition)][1]/*[local-name()='Platform']"
    )

    if ($null -eq $node) {
        Throw-RadError "Não encontrei a tag Platform padrão no PropertyGroup principal do cbproj."
    }

    if ($node.InnerText.Trim() -ceq $canonical) {
        return $false
    }

    $node.InnerText = $canonical
    return $true
}

function Set-SelectedProjectConfig {
    param(
        [Parameter(Mandatory = $true)][System.Xml.XmlDocument]$Document,
        [Parameter(Mandatory = $true)][string]$Config,
        [Parameter(Mandatory = $true)][string]$ValidationPlatform
    )

    $canonical = Resolve-BuildConfiguration `
        -Document $Document `
        -RequestedConfig $Config `
        -Platform $ValidationPlatform

    $node = $Document.SelectSingleNode(
        "/*[local-name()='Project']/*[local-name()='PropertyGroup'][not(@Condition)][1]/*[local-name()='Config']"
    )

    if ($null -eq $node) {
        Throw-RadError "Não encontrei a tag Config padrão no PropertyGroup principal do cbproj."
    }

    if ($node.InnerText.Trim() -ceq $canonical) {
        return $false
    }

    $node.InnerText = $canonical
    return $true
}

function Show-PlatformsTable {
    param([Parameter(Mandatory = $true)][System.Xml.XmlDocument]$Document)

    $selected = Get-SelectedProjectPlatform -Document $Document

    $rows = @(
        Get-ConfiguredPlatforms -Document $Document |
            ForEach-Object {
                [PSCustomObject]@{
                    Platform = if ($_ -ieq $selected) { "$_*" } else { $_ }
                }
            }
    )

    Write-Host ""
    $rows | Format-Table -AutoSize | Out-Host
    Write-RadInfo "* = Platform atualmente selecionada no .cbproj / RAD Studio"
}

function Show-PlatformConfigTable {
    param(
        [Parameter(Mandatory = $true)][System.Xml.XmlDocument]$Document,
        [string]$Platform
    )

    $selectedPlatform = Get-SelectedProjectPlatform -Document $Document
    $selectedConfig = Get-SelectedProjectConfig -Document $Document
    $matrix = @(Get-PlatformConfigMatrix -Document $Document)

    if (-not [string]::IsNullOrWhiteSpace($Platform)) {
        $canonicalPlatform = Resolve-Platform `
            -Document $Document `
            -RequestedPlatform $Platform

        $matrix = @(
            $matrix |
                Where-Object { $_.Platform -ieq $canonicalPlatform }
        )
    }

    $rows = @(
        $matrix |
            ForEach-Object {
                $isSelectedPair = (
                    $_.Platform -ieq $selectedPlatform -and
                    $_.Config -ieq $selectedConfig
                )

                [PSCustomObject]@{
                    Platform = if ($isSelectedPair) { "$($_.Platform)*" } else { $_.Platform }
                    Config = if ($isSelectedPair) { "$($_.Config)*" } else { $_.Config }
                }
            }
    )

    Write-Host ""
    $rows | Format-Table -Property Platform, Config -AutoSize | Out-Host
    Write-RadInfo "* = combinação atualmente selecionada no .cbproj / RAD Studio"
}

$script:CppBuilderVersionCatalogLoaded = $false
$script:CppBuilderVersionCatalog = @()

function Get-CppBuilderVersionCatalog {
    if ($script:CppBuilderVersionCatalogLoaded) {
        return @($script:CppBuilderVersionCatalog)
    }

    $script:CppBuilderVersionCatalogLoaded = $true
    $catalogPath = Join-Path $PSScriptRoot "cbversions.json"

    if (-not (Test-Path -LiteralPath $catalogPath -PathType Leaf)) {
        $script:CppBuilderVersionCatalog = @()
        return @()
    }

    try {
        $json = Get-Content `
            -LiteralPath $catalogPath `
            -Raw `
            -Encoding UTF8 `
            -ErrorAction Stop

        if ([string]::IsNullOrWhiteSpace($json)) {
            $script:CppBuilderVersionCatalog = @()
            return @()
        }

        $parsed = @($json | ConvertFrom-Json -ErrorAction Stop)
        $validEntries = New-Object System.Collections.Generic.List[object]

        foreach ($entry in $parsed) {
            if ($null -eq $entry) {
                continue
            }

            $nameProperty = $entry.PSObject.Properties["nome_comercial"]
            if (
                $null -eq $nameProperty -or
                [string]::IsNullOrWhiteSpace([string]$nameProperty.Value)
            ) {
                continue
            }

            $validEntries.Add($entry)
        }

        $script:CppBuilderVersionCatalog = $validEntries.ToArray()
    }
    catch {
        # O catálogo é apenas enriquecimento visual. Se estiver ausente, inválido
        # ou for de uma versão futura ainda não conhecida, o comportamento antigo
        # do rad-tools continua sendo usado sem bloquear nenhuma operação.
        $script:CppBuilderVersionCatalog = @()
    }

    return @($script:CppBuilderVersionCatalog)
}

function Get-CppBuilderVersionMetadata {
    param(
        [AllowEmptyString()][string]$StudioVersion
    )

    if ([string]::IsNullOrWhiteSpace($StudioVersion)) {
        return $null
    }

    $catalog = @(Get-CppBuilderVersionCatalog)
    if ($catalog.Count -eq 0) {
        return $null
    }

    $requested = $StudioVersion.Trim()

    $catalogEntry = $catalog |
        Where-Object {
            $internalProperty = $_.PSObject.Properties["versao_interna_studio"]
            $null -ne $internalProperty -and
            -not [string]::IsNullOrWhiteSpace([string]$internalProperty.Value) -and
            ([string]$internalProperty.Value).Trim() -ieq $requested
        } |
        Select-Object -First 1

    if ($null -ne $catalogEntry) {
        return $catalogEntry
    }

    # Algumas chaves/instalações podem expor algo como 19.0.0 em vez de 19.0.
    # Nesse caso comparamos somente Major/Minor com a versão interna catalogada.
    try {
        $requestedVersion = [version]$requested
    }
    catch {
        return $null
    }

    foreach ($entry in $catalog) {
        $internalProperty = $entry.PSObject.Properties["versao_interna_studio"]
        if (
            $null -eq $internalProperty -or
            [string]::IsNullOrWhiteSpace([string]$internalProperty.Value)
        ) {
            continue
        }

        try {
            $catalogVersion = [version]([string]$internalProperty.Value)
        }
        catch {
            continue
        }

        if (
            $catalogVersion.Major -eq $requestedVersion.Major -and
            $catalogVersion.Minor -eq $requestedVersion.Minor
        ) {
            return $entry
        }
    }

    return $null
}

function Format-RadStudioInstallationIdentity {
    param(
        [Parameter(Mandatory = $true)][object]$Installation
    )

    $version = [string]$Installation.Version
    $metadata = $Installation.PSObject.Properties["CppBuilderVersion"]

    if ($null -ne $metadata) {
        $metadata = $metadata.Value
    }
    else {
        $metadata = $null
    }

    if ($null -eq $metadata) {
        $metadata = Get-CppBuilderVersionMetadata -StudioVersion $version
    }

    if ($null -eq $metadata) {
        return "RAD Studio $version"
    }

    $parts = New-Object System.Collections.Generic.List[string]
    $commercialProperty = $metadata.PSObject.Properties["nome_comercial"]
    $codenameProperty = $metadata.PSObject.Properties["codinome"]
    $yearProperty = $metadata.PSObject.Properties["ano_lancamento"]

    if (
        $null -ne $commercialProperty -and
        -not [string]::IsNullOrWhiteSpace([string]$commercialProperty.Value)
    ) {
        $parts.Add(([string]$commercialProperty.Value).Trim())
    }

    $parts.Add("RAD Studio $version")

    if (
        $null -ne $codenameProperty -and
        -not [string]::IsNullOrWhiteSpace([string]$codenameProperty.Value)
    ) {
        $parts.Add(([string]$codenameProperty.Value).Trim())
    }

    if (
        $null -ne $yearProperty -and
        -not [string]::IsNullOrWhiteSpace([string]$yearProperty.Value)
    ) {
        $parts.Add([string]$yearProperty.Value)
    }

    return ($parts -join " | ")
}

function Get-RadStudioInstallations {
    $found = New-Object System.Collections.Generic.List[object]

    function Add-RadInstallationCandidate {
        param(
            [AllowEmptyString()][string]$RootDir,
            [AllowEmptyString()][string]$Version,
            [AllowEmptyString()][string]$Source
        )

        if ([string]::IsNullOrWhiteSpace($RootDir)) {
            return
        }

        try {
            $fullRoot = [System.IO.Path]::GetFullPath(
                $RootDir.Trim().TrimEnd("\")
            )
        }
        catch {
            return
        }

        $rsvars = Join-Path $fullRoot "bin\rsvars.bat"
        $bdsExe = Join-Path $fullRoot "bin\bds.exe"

        # Para o BuilderBridge/rad-tools consideramos uma instalação utilizável
        # quando existe o ambiente do toolchain. bds.exe é registrado também
        # para distinguir uma instalação completa da IDE quando possível.
        if (-not (Test-Path -LiteralPath $rsvars -PathType Leaf)) {
            return
        }

        $existing = $found |
            Where-Object { $_.RootDir -ieq $fullRoot } |
            Select-Object -First 1

        if ($null -ne $existing) {
            return
        }

        if ([string]::IsNullOrWhiteSpace($Version)) {
            $Version = Split-Path -Leaf $fullRoot
        }

        $cppBuilderVersion = Get-CppBuilderVersionMetadata -StudioVersion $Version

        $found.Add([PSCustomObject]@{
            Version = $Version
            RootDir = $fullRoot
            RsVars = $rsvars
            BdsExe = if (Test-Path -LiteralPath $bdsExe -PathType Leaf) {
                $bdsExe
            }
            else {
                $null
            }
            HasIde = (Test-Path -LiteralPath $bdsExe -PathType Leaf)
            Source = $Source
            CppBuilderVersion = $cppBuilderVersion
        })
    }

    # Seleções explícitas/ambiente atual entram primeiro.
    if (-not [string]::IsNullOrWhiteSpace($env:RAD_BDS)) {
        Add-RadInstallationCandidate `
            -RootDir $env:RAD_BDS `
            -Version $null `
            -Source "RAD_BDS"
    }

    if (-not [string]::IsNullOrWhiteSpace($env:BDS)) {
        Add-RadInstallationCandidate `
            -RootDir $env:BDS `
            -Version $null `
            -Source "BDS"
    }

    $registryRoots = @(
        "HKCU:\Software\Embarcadero\BDS",
        "HKLM:\Software\Embarcadero\BDS",
        "HKLM:\Software\WOW6432Node\Embarcadero\BDS"
    )

    foreach ($registryRoot in $registryRoots) {
        if (-not (Test-Path -LiteralPath $registryRoot)) {
            continue
        }

        foreach ($key in @(
            Get-ChildItem -LiteralPath $registryRoot -ErrorAction SilentlyContinue
        )) {
            try {
                $properties = Get-ItemProperty `
                    -LiteralPath $key.PSPath `
                    -ErrorAction Stop

                Add-RadInstallationCandidate `
                    -RootDir ([string]$properties.RootDir) `
                    -Version ([string]$key.PSChildName) `
                    -Source "Registry"
            }
            catch {
                # Chave incompleta/sem acesso: ignora.
            }
        }
    }

    $studioRoots = @(
        "${env:ProgramFiles(x86)}\Embarcadero\Studio",
        "$env:ProgramFiles\Embarcadero\Studio"
    )

    foreach ($studioRoot in $studioRoots) {
        if (
            [string]::IsNullOrWhiteSpace($studioRoot) -or
            -not (Test-Path -LiteralPath $studioRoot -PathType Container)
        ) {
            continue
        }

        foreach ($versionDirectory in @(
            Get-ChildItem `
                -LiteralPath $studioRoot `
                -Directory `
                -ErrorAction SilentlyContinue
        )) {
            Add-RadInstallationCandidate `
                -RootDir $versionDirectory.FullName `
                -Version $versionDirectory.Name `
                -Source "ProgramFiles"
        }
    }

    return $found.ToArray()
}

function Format-RadStudioInstallations {
    param(
        [Parameter(Mandatory = $true)]
        [AllowEmptyCollection()]
        [object[]]$Installations
    )

    if ($Installations.Count -eq 0) {
        return "  (nenhuma instalação detectada)"
    }

    return (
        $Installations |
            Sort-Object {
                try {
                    [version]$_.Version
                }
                catch {
                    [version]"0.0"
                }
            } -Descending |
            ForEach-Object {
                $ide = if ($_.HasIde) { "IDE+Toolchain" } else { "Toolchain" }
                $identity = Format-RadStudioInstallationIdentity -Installation $_

                "  - {0} | {1} | {2}" -f `
                    $identity,
                    $ide,
                    $_.RootDir
            }
    ) -join [Environment]::NewLine
}

function Resolve-RadStudioInstallation {
    param(
        [switch]$Required
    )

    $installations = @(Get-RadStudioInstallations)

    if ($installations.Count -eq 0) {
        if ($Required) {
            Throw-RadError @"
Nenhuma instalação utilizável do RAD Studio/C++Builder foi encontrada.

O rad-tools NÃO inclui nem redistribui o toolchain da Embarcadero.
Instale o RAD Studio ou C++Builder separadamente e mantenha uma licença válida.

Esperado:
  <BDS>\bin\rsvars.bat
"@
        }

        return $null
    }

    # RAD_BDS é a seleção explícita para o rad-tools/BuilderBridge.
    if (-not [string]::IsNullOrWhiteSpace($env:RAD_BDS)) {
        $requestedRoot = try {
            [System.IO.Path]::GetFullPath(
                $env:RAD_BDS.Trim().TrimEnd("\")
            )
        }
        catch {
            $env:RAD_BDS
        }

        $selected = $installations |
            Where-Object { $_.RootDir -ieq $requestedRoot } |
            Select-Object -First 1

        if ($null -eq $selected) {
            Throw-RadError @"
RAD_BDS aponta para uma instalação inválida/não detectada:
  $env:RAD_BDS

Instalações encontradas:
$(Format-RadStudioInstallations -Installations $installations)
"@
        }

        return $selected
    }

    # Se a sessão já veio de um rsvars/RAD específico, respeita BDS.
    if (-not [string]::IsNullOrWhiteSpace($env:BDS)) {
        $currentRoot = try {
            [System.IO.Path]::GetFullPath(
                $env:BDS.Trim().TrimEnd("\")
            )
        }
        catch {
            $env:BDS
        }

        $selected = $installations |
            Where-Object { $_.RootDir -ieq $currentRoot } |
            Select-Object -First 1

        if ($null -ne $selected) {
            return $selected
        }
    }

    if ($installations.Count -eq 1) {
        return $installations[0]
    }

    # Com múltiplas versões, não escolhe arbitrariamente.
    # A extensão VS Code poderá preencher RAD_BDS via Quick Pick.
    Throw-RadError @"
Foram encontradas $($installations.Count) instalações do RAD Studio/C++Builder.

O rad-tools não vai escolher uma versão arbitrariamente.

Instalações encontradas:
$(Format-RadStudioInstallations -Installations $installations)

Selecione uma delas para esta sessão definindo RAD_BDS, por exemplo:

  `$env:RAD_BDS = "C:\Program Files (x86)\Embarcadero\Studio\22.0"

Depois execute o comando novamente.

Na extensão BuilderBridge, esta seleção pode ser apresentada como Quick Pick
e armazenada apenas na sessão atual do VS Code.
"@
}


function Get-BuildConfigurationKey {
    param(
        [Parameter(Mandatory = $true)][System.Xml.XmlDocument]$Document,
        [Parameter(Mandatory = $true)][string]$Config
    )

    $definition = @(
        Get-BuildConfigurationDefinitions -Document $Document
    ) |
        Where-Object { $_.Name -ieq $Config } |
        Select-Object -First 1

    if ($null -eq $definition) {
        return $null
    }

    return $definition.Key
}

function Get-Win32CompilerSelection {
    param(
        [Parameter(Mandatory = $true)][System.Xml.XmlDocument]$Document,
        [Parameter(Mandatory = $true)][string]$Platform,
        [Parameter(Mandatory = $true)][string]$Config
    )

    if ($Platform -ine "Win32") {
        return [PSCustomObject]@{
            Mode = "NotApplicable"
            IsExplicit = $false
            UseClassicCompiler = $null
            Value = $null
            Source = $null
        }
    }

    $configKey = Get-BuildConfigurationKey `
        -Document $Document `
        -Config $Config

    $bestNode = $null
    $bestScore = -1
    $bestIndex = -1
    $index = 0

    foreach ($node in @(
        $Document.SelectNodes("//*[local-name()='BCC_UseClassicCompiler']")
    )) {
        $index++

        $value = $node.InnerText.Trim()

        if (
            $value -ine "true" -and
            $value -ine "false"
        ) {
            continue
        }

        $parent = $node.ParentNode
        $parentCondition = ""

        if (
            $null -ne $parent -and
            $parent.NodeType -eq [System.Xml.XmlNodeType]::Element -and
            $parent.HasAttribute("Condition")
        ) {
            $parentCondition = $parent.GetAttribute("Condition")
        }

        $nodeCondition = if ($node.HasAttribute("Condition")) {
            $node.GetAttribute("Condition")
        }
        else {
            ""
        }

        $condition = ($parentCondition + " " + $nodeCondition).Trim()
        $score = 0
        $applicable = $true

        if ([string]::IsNullOrWhiteSpace($condition)) {
            $score = 1
        }
        else {
            $conditionLower = $condition.ToLowerInvariant()

            # Cfg_<N>_<Platform> é o caso mais específico produzido pelo RAD.
            if (-not [string]::IsNullOrWhiteSpace($configKey)) {
                $configPlatformToken = '$(' + $configKey + '_' + $Platform + ')'
                $configToken = '$(' + $configKey + ')'

                if (
                    $condition.IndexOf(
                        $configPlatformToken,
                        [System.StringComparison]::OrdinalIgnoreCase
                    ) -ge 0
                ) {
                    $score += 100
                }
                elseif (
                    $condition.IndexOf(
                        $configToken,
                        [System.StringComparison]::OrdinalIgnoreCase
                    ) -ge 0
                ) {
                    $score += 70
                }
                elseif ($conditionLower -match '\$\(cfg_[^)]+\)') {
                    # A propriedade pertence a outra Build Configuration.
                    $applicable = $false
                }
            }

            if ($applicable -and $conditionLower.Contains('$(platform)')) {
                if (
                    $condition.IndexOf(
                        $Platform,
                        [System.StringComparison]::OrdinalIgnoreCase
                    ) -ge 0
                ) {
                    $score += 20
                }
                else {
                    $applicable = $false
                }
            }

            if ($applicable -and $conditionLower.Contains('$(config)')) {
                if (
                    $condition.IndexOf(
                        $Config,
                        [System.StringComparison]::OrdinalIgnoreCase
                    ) -ge 0
                ) {
                    $score += 20
                }
                else {
                    $applicable = $false
                }
            }

            # Condition desconhecida, mas sem referência a outro Cfg/Platform/Config:
            # deixa como fallback de baixa prioridade.
            if ($applicable -and $score -eq 0) {
                $score = 2
            }
        }

        if (-not $applicable) {
            continue
        }

        # Maior especificidade vence; empate segue a ordem do MSBuild:
        # propriedade mais abaixo no arquivo sobrepõe a anterior.
        if (
            $score -gt $bestScore -or
            ($score -eq $bestScore -and $index -gt $bestIndex)
        ) {
            $bestNode = $node
            $bestScore = $score
            $bestIndex = $index
        }
    }

    if ($null -eq $bestNode) {
        return [PSCustomObject]@{
            Mode = "ProjectDefault"
            IsExplicit = $false
            UseClassicCompiler = $null
            Value = $null
            Source = "BCC_UseClassicCompiler não definido para $Platform/$Config"
        }
    }

    $useClassic = $bestNode.InnerText.Trim() -ieq "true"

    return [PSCustomObject]@{
        Mode = if ($useClassic) { "Classic" } else { "ClangWin32" }
        IsExplicit = $true
        UseClassicCompiler = $useClassic
        Value = if ($useClassic) { "true" } else { "false" }
        Source = "cbproj"
    }
}

function Assert-Win32CompilerAvailable {
    param(
        [Parameter(Mandatory = $true)][System.Xml.XmlDocument]$Document,
        [Parameter(Mandatory = $true)][string]$Platform,
        [Parameter(Mandatory = $true)][string]$Config
    )

    if ($Platform -ine "Win32") {
        return
    }

    $selection = Get-Win32CompilerSelection `
        -Document $Document `
        -Platform $Platform `
        -Config $Config

    if ($selection.Mode -eq "Classic") {
        if ($null -eq (Get-Command "bcc32.exe" -ErrorAction SilentlyContinue)) {
            Throw-RadError @"
O cbproj exige o compilador Win32 clássico:

  BCC_UseClassicCompiler=true
  Platform=$Platform
  Config=$Config

Mas bcc32.exe não foi encontrado na instalação RAD Studio/C++Builder atualmente selecionada.

Selecione uma instalação que ainda contenha o BCC32 clássico ou altere
explicitamente o projeto pelo RAD Studio.
"@
        }

        return
    }

    if ($selection.Mode -eq "ClangWin32") {
        if ($null -eq (Get-Command "bcc32c.exe" -ErrorAction SilentlyContinue)) {
            Throw-RadError @"
O cbproj exige o compilador Clang Win32/BCC32C:

  BCC_UseClassicCompiler=false
  Platform=$Platform
  Config=$Config

Mas bcc32c.exe não foi encontrado na instalação RAD Studio/C++Builder atualmente selecionada.
"@
        }

        return
    }

    # Projeto muito antigo: não força BCC_UseClassicCompiler.
    # Ao menos um compilador Win32 precisa existir; os targets do próprio RAD
    # decidirão qual deles é o padrão daquela versão.
    $hasClassic = $null -ne (
        Get-Command "bcc32.exe" -ErrorAction SilentlyContinue
    )

    $hasClang = $null -ne (
        Get-Command "bcc32c.exe" -ErrorAction SilentlyContinue
    )

    if (-not $hasClassic -and -not $hasClang) {
        Throw-RadError @"
O projeto Win32 não define BCC_UseClassicCompiler e nenhum compilador Win32
foi encontrado na instalação RAD Studio/C++Builder selecionada.

Esperado pelo menos um:
  bcc32.exe   (clássico)
  bcc32c.exe  (Clang Win32)
"@
    }
}

function Find-RsVars {
    param(
        [switch]$Required
    )

    $installation = Resolve-RadStudioInstallation -Required:$Required

    if ($null -eq $installation) {
        return $null
    }

    return $installation.RsVars
}

function Import-RadEnvironment {
    param([Parameter(Mandatory = $true)][string]$RsVarsPath)

    $command = 'call "{0}" >nul && set' -f $RsVarsPath
    $lines = & $env:ComSpec /d /s /c $command

    if ($LASTEXITCODE -ne 0) {
        Throw-RadError "rsvars.bat retornou o código $LASTEXITCODE."
    }

    foreach ($line in $lines) {
        $separator = $line.IndexOf("=")

        if ($separator -le 0) {
            continue
        }

        $name = $line.Substring(0, $separator)
        $value = $line.Substring($separator + 1)

        [System.Environment]::SetEnvironmentVariable(
            $name,
            $value,
            [System.EnvironmentVariableTarget]::Process
        )
    }
}

function Get-ExecutableVersionLine {
    param(
        [Parameter(Mandatory = $true)][string]$Executable,
        [string[]]$Arguments = @("--version")
    )

    try {
        $command = Get-Command $Executable -ErrorAction Stop
        $output = @(& $command.Source @Arguments 2>&1)
        $first = $output | Where-Object { -not [string]::IsNullOrWhiteSpace([string]$_) } | Select-Object -First 1

        if ($null -ne $first) {
            return [string]$first
        }

        $fileVersion = [System.Diagnostics.FileVersionInfo]::GetVersionInfo($command.Source).FileVersion

        if (-not [string]::IsNullOrWhiteSpace($fileVersion)) {
            return "$Executable $fileVersion"
        }
    }
    catch {
        return $null
    }

    return $null
}

function Show-ToolchainVersions {
    param(
        [string]$RsVarsPath,
        [string]$Platform,
        [System.Xml.XmlDocument]$Document,
        [string]$Config,
        [switch]$AsText
    )

    if (-not $AsText -and [string]::IsNullOrWhiteSpace($Platform)) {
        throw "Platform é obrigatório quando -AsText não for utilizado."
    }

    # No modo Sobre/Help, tenta descobrir e carregar o ambiente RAD
    # automaticamente caso ainda não tenha sido carregado.
    if ($AsText -and [string]::IsNullOrWhiteSpace($RsVarsPath)) {
        try {
            $detectedRsVars = Find-RsVars

            if (-not [string]::IsNullOrWhiteSpace($detectedRsVars)) {
                $RsVarsPath = $detectedRsVars

                if ([string]::IsNullOrWhiteSpace($env:BDS)) {
                    Import-RadEnvironment -RsVarsPath $RsVarsPath
                }
            }
        }
        catch {
            # No help/sobre, ausência do RAD não deve matar o script.
        }
    }

    $msbuildCommand = Get-Command "msbuild.exe" -ErrorAction SilentlyContinue
    $bcc32Command   = Get-Command "bcc32.exe"   -ErrorAction SilentlyContinue
    $bcc32cCommand  = Get-Command "bcc32c.exe"  -ErrorAction SilentlyContinue
    $bcc64Command   = Get-Command "bcc64.exe"   -ErrorAction SilentlyContinue
    $bcc64xCommand  = Get-Command "bcc64x.exe"  -ErrorAction SilentlyContinue

    $msbuildVersion = $null
    $bcc32Version   = $null
    $bcc32cVersion  = $null
    $bcc64Version   = $null
    $bcc64xVersion  = $null

    if ($null -ne $msbuildCommand) {
        $msbuildVersion = Get-ExecutableVersionLine `
            -Executable "msbuild.exe" `
            -Arguments @("-version", "-nologo")
    }

    if ($null -ne $bcc32Command) {
        $bcc32Version = Get-ExecutableVersionLine `
            -Executable "bcc32.exe"
    }

    if ($null -ne $bcc32cCommand) {
        $bcc32cVersion = Get-ExecutableVersionLine `
            -Executable "bcc32c.exe"
    }

    if ($null -ne $bcc64Command) {
        $bcc64Version = Get-ExecutableVersionLine `
            -Executable "bcc64.exe"
    }

    if ($null -ne $bcc64xCommand) {
        $bcc64xVersion = Get-ExecutableVersionLine `
            -Executable "bcc64x.exe"
    }

    $lines = New-Object System.Collections.Generic.List[string]

    # ============================================================
    # MODO SOBRE / HELP
    # ============================================================
    if ($AsText) {
        $lines.Add("PowerShell")
        $lines.Add("  Versão          : $($PSVersionTable.PSVersion)")
        $lines.Add("  Edição          : $($PSVersionTable.PSEdition)")
        if ($PSVersionTable.PSEdition.ToLower() -eq "desktop"){
            $lines.Add("    RECOMENDAÇÃO URGENTE: Use o PowerShell 7 ou superior! ")
            $lines.Add("    - Nessa versão legada Pode exibir caracteres UTF-8, acentos e emojis incorretamente. ")
            $lines.Add("    - O funcionamento do script não é afetado; o problema é apenas visual, no Windows PowerShell Legado. ")
            $lines.Add("    - Para melhor experiência, execute o script usando pwsh.exe (ou baixe e instale pelo link https://aka.ms/PowerShell-Release?tag=v7.6.5). ")


        }

        $lines.Add("")

        $lines.Add("RAD Studio")

        try {
            $radInstallations = @(Get-RadStudioInstallations)

            if ($radInstallations.Count -gt 0) {
                $lines.Add("  Instalações      : $($radInstallations.Count)")

                foreach ($installation in $radInstallations) {
                    $selectedMark = if (
                        -not [string]::IsNullOrWhiteSpace($env:BDS) -and
                        $installation.RootDir -ieq $env:BDS.TrimEnd("\")
                    ) {
                        " *"
                    }
                    else {
                        ""
                    }

                    $lines.Add(
                        "    {0}{1} -> {2}" -f `
                        $installation.Version,
                        $selectedMark,
                        $installation.RootDir
                    )
                }

                if ($radInstallations.Count -gt 1) {
                    $lines.Add("  Seleção explícita: use RAD_BDS na sessão quando houver múltiplas versões")
                }
            }
            else {
                $lines.Add("  Instalações      : nenhuma detectada")
            }
        }
        catch {
            $lines.Add("  Instalações      : não foi possível enumerar")
        }

        if (-not [string]::IsNullOrWhiteSpace($env:BDS)) {
            $lines.Add("  BDS              : $env:BDS")
        }
        else {
            $lines.Add("  BDS              : não detectado")
        }

        if (-not [string]::IsNullOrWhiteSpace($RsVarsPath)) {
            $lines.Add("  rsvars.bat       : $RsVarsPath")
        }
        else {
            $lines.Add("  rsvars.bat       : não encontrado")
        }

        $lines.Add("")
        $lines.Add("MSBuild")

        if ($null -ne $msbuildCommand) {
            if (-not [string]::IsNullOrWhiteSpace($msbuildVersion)) {
                $lines.Add("  Versão           : $msbuildVersion")
            }
            else {
                $lines.Add("  Versão           : não identificada")
            }

            $lines.Add("  Executável       : $($msbuildCommand.Source)")
        }
        else {
            $lines.Add("  Status           : não encontrado")
        }

        $lines.Add("")
        $lines.Add("Compiladores C++")

        if ($null -ne $bcc32Command) {
            $lines.Add("  Win32 / BCC32    : $bcc32Version")
            $lines.Add("  Executável       : $($bcc32Command.Source)")
        }
        else {
            $lines.Add("  Win32 / BCC32    : não encontrado")
        }

        $lines.Add("")

        if ($null -ne $bcc32cCommand) {
            $lines.Add("  Win32 / BCC32C   : $bcc32cVersion")
            $lines.Add("  Executável       : $($bcc32cCommand.Source)")
        }
        else {
            $lines.Add("  Win32 / BCC32C   : não encontrado")
        }

        $lines.Add("")

        if ($null -ne $bcc64Command) {
            $lines.Add("  Win64 / BCC64    : $bcc64Version")
            $lines.Add("  Executável       : $($bcc64Command.Source)")
        }
        else {
            $lines.Add("  Win64 / BCC64    : não encontrado")
        }

        $lines.Add("")

        if ($null -ne $bcc64xCommand) {
            $lines.Add("  Win64x / BCC64X  : $bcc64xVersion")
            $lines.Add("  Executável       : $($bcc64xCommand.Source)")
        }
        else {
            $lines.Add("  Win64x / BCC64X  : não encontrado")
        }

        $lines.Add("")
        $lines.Add("Seleção Win32")
        $lines.Add("  BCC32 clássico   : suportado quando BCC_UseClassicCompiler=true")
        $lines.Add("  BCC32C / Clang   : suportado quando BCC_UseClassicCompiler=false")
        $lines.Add("  Projeto legado   : se a property não existir, o script não força valor")

        return ($lines -join [Environment]::NewLine)
    }

    # ============================================================
    # MODO COMPILAÇÃO
    # ============================================================

    $lines.Add("Toolchain")
    $lines.Add("---------")
    $lines.Add("PowerShell : $($PSVersionTable.PSVersion)")

    if (-not [string]::IsNullOrWhiteSpace($env:BDS)) {
        $lines.Add("RAD/BDS    : $env:BDS")
    }

    if (-not [string]::IsNullOrWhiteSpace($RsVarsPath)) {
        $lines.Add("rsvars.bat : $RsVarsPath")
    }

    if (-not [string]::IsNullOrWhiteSpace($msbuildVersion)) {
        $lines.Add("MSBuild    : $msbuildVersion")
    }

    if ($Platform -ieq "Win32") {
        if ($null -ne $bcc32Command) {
            $lines.Add("BCC32      : $bcc32Version")
        }
        else {
            $lines.Add("BCC32      : não encontrado")
        }

        if ($null -ne $bcc32cCommand) {
            $lines.Add("BCC32C     : $bcc32cVersion")
        }
        else {
            $lines.Add("BCC32C     : não encontrado")
        }

        if (
            $null -ne $Document -and
            -not [string]::IsNullOrWhiteSpace($Config)
        ) {
            $win32Selection = Get-Win32CompilerSelection `
                -Document $Document `
                -Platform $Platform `
                -Config $Config

            if ($win32Selection.Mode -eq "Classic") {
                $lines.Add("Selecionado: BCC32 clássico")
                $lines.Add("cbproj     : BCC_UseClassicCompiler=true")
            }
            elseif ($win32Selection.Mode -eq "ClangWin32") {
                $lines.Add("Selecionado: BCC32C / Clang Win32")
                $lines.Add("cbproj     : BCC_UseClassicCompiler=false")
            }
            else {
                $lines.Add("Selecionado: padrão do projeto/RAD Studio")
                $lines.Add("cbproj     : BCC_UseClassicCompiler não definido")
            }
        }
        else {
            $lines.Add("Selecionado: depende do cbproj/configuração Win32")
        }
    }
    elseif ($Platform -ieq "Win64x") {
        if ($null -ne $bcc64xCommand) {
            $lines.Add("BCC64X     : $bcc64xVersion")
            $lines.Add("Selecionado: BCC64X")
        }
        else {
            $lines.Add("BCC64X     : não encontrado")
            $lines.Add("Selecionado: indisponível")
        }
    }
    elseif ($Platform -ieq "Win64") {
        if ($null -ne $bcc64Command) {
            $lines.Add("BCC64      : $bcc64Version")
            $lines.Add("Selecionado: BCC64")
        }
        elseif ($null -ne $bcc64xCommand) {
            $lines.Add("BCC64X     : $bcc64xVersion")
            $lines.Add("Selecionado: BCC64X")
        }
        else {
            $lines.Add("Compilador : não encontrado")
            $lines.Add("Selecionado: indisponível")
        }
    }
    else {
        $lines.Add("Plataforma : $Platform")
        $lines.Add("Selecionado: definido pelo toolchain do RAD Studio")
    }

    $text = $lines -join [Environment]::NewLine

    Write-Host ""
    Write-Host $text
    Write-Host ""
}

function Initialize-RadToolchain {
    param([Parameter(Mandatory = $true)][bool]$Required)

    $rsvars = Find-RsVars -Required:$Required

    if ($null -eq $rsvars) {
        Write-RadWarn "RAD Studio/C++Builder não localizado. Operações que não exigem toolchain ainda podem continuar."
        return $null
    }

    Import-RadEnvironment -RsVarsPath $rsvars

    if ($Required -and $null -eq (Get-Command "msbuild.exe" -ErrorAction SilentlyContinue)) {
        Throw-RadError "MSBuild.exe não ficou disponível depois do rsvars.bat."
    }

    return $rsvars
}

function Resolve-PathFromProjectOrCurrent {
    param(
        [Parameter(Mandatory = $true)][string]$Value,
        [Parameter(Mandatory = $true)][string]$ProjectDirectory
    )

    if ([System.IO.Path]::IsPathRooted($Value)) {
        return [System.IO.Path]::GetFullPath($Value)
    }

    $fromCurrent = Join-Path (Get-Location).Path $Value

    if (Test-Path -LiteralPath $fromCurrent) {
        return [System.IO.Path]::GetFullPath($fromCurrent)
    }

    return [System.IO.Path]::GetFullPath((Join-Path $ProjectDirectory $Value))
}

function Get-CppCompileNodes {
    param([Parameter(Mandatory = $true)][System.Xml.XmlDocument]$Document)

    return @(
        $Document.SelectNodes("//*[local-name()='CppCompile'][@Include]")
    )
}

function Resolve-CppIncludePhysicalPath {
    param(
        [Parameter(Mandatory = $true)][string]$Include,
        [Parameter(Mandatory = $true)][string]$ProjectDirectory
    )

    if ($Include -match '\$\(') {
        return $null
    }

    if ([System.IO.Path]::IsPathRooted($Include)) {
        return [System.IO.Path]::GetFullPath($Include)
    }

    return [System.IO.Path]::GetFullPath((Join-Path $ProjectDirectory $Include))
}

function Find-CppNodeForFile {
    param(
        [Parameter(Mandatory = $true)][System.Xml.XmlDocument]$Document,
        [Parameter(Mandatory = $true)][string]$ProjectDirectory,
        [Parameter(Mandatory = $true)][string]$CppPath
    )

    $target = [System.IO.Path]::GetFullPath($CppPath)

    foreach ($node in Get-CppCompileNodes -Document $Document) {
        $include = $node.GetAttribute("Include")
        $physical = Resolve-CppIncludePhysicalPath -Include $include -ProjectDirectory $ProjectDirectory

        if ($null -ne $physical -and $physical -ieq $target) {
            return $node
        }
    }

    return $null
}

function New-ElementLikeProject {
    param(
        [Parameter(Mandatory = $true)][System.Xml.XmlDocument]$Document,
        [Parameter(Mandatory = $true)][string]$Name
    )

    $namespaceUri = $Document.DocumentElement.NamespaceURI

    if ([string]::IsNullOrWhiteSpace($namespaceUri)) {
        return $Document.CreateElement($Name)
    }

    return $Document.CreateElement($Name, $namespaceUri)
}

function Get-MaxBuildOrder {
    param([Parameter(Mandatory = $true)][System.Xml.XmlDocument]$Document)

    $max = -1

    # BuildOrder também existe em itens <None>, como headers individuais.
    # Considerar todos evita colisão de ordem entre CppCompile/None/LibFiles/etc.
    foreach ($node in @($Document.SelectNodes("//*[local-name()='BuildOrder']"))) {
        $parsed = 0

        if ([int]::TryParse($node.InnerText.Trim(), [ref]$parsed) -and $parsed -gt $max) {
            $max = $parsed
        }
    }

    return $max
}

function Get-OrCreateCppItemGroup {
    param([Parameter(Mandatory = $true)][System.Xml.XmlDocument]$Document)

    $cppNode = Get-CppCompileNodes -Document $Document | Select-Object -First 1

    if ($null -ne $cppNode) {
        return $cppNode.ParentNode
    }

    $buildConfigNode = $Document.SelectSingleNode("//*[local-name()='BuildConfiguration'][@Include]")

    if ($null -ne $buildConfigNode) {
        return $buildConfigNode.ParentNode
    }

    $group = New-ElementLikeProject -Document $Document -Name "ItemGroup"
    [void]$Document.DocumentElement.AppendChild($Document.CreateWhitespace("`r`n    "))
    [void]$Document.DocumentElement.AppendChild($group)

    return $group
}

function Ensure-FormResource {
    param(
        [Parameter(Mandatory = $true)][System.Xml.XmlDocument]$Document,
        [Parameter(Mandatory = $true)][System.Xml.XmlElement]$ItemGroup,
        [Parameter(Mandatory = $true)][string]$DfmRelativePath,
        [Parameter(Mandatory = $true)][string]$ProjectDirectory
    )

    $dfmPhysical = [System.IO.Path]::GetFullPath((Join-Path $ProjectDirectory $DfmRelativePath))

    foreach ($node in @($Document.SelectNodes("//*[local-name()='FormResources'][@Include]"))) {
        $include = $node.GetAttribute("Include")

        if ($include -match '\$\(') {
            continue
        }

        $physical = if ([System.IO.Path]::IsPathRooted($include)) {
            [System.IO.Path]::GetFullPath($include)
        }
        else {
            [System.IO.Path]::GetFullPath((Join-Path $ProjectDirectory $include))
        }

        if ($physical -ieq $dfmPhysical) {
            return
        }
    }

    $formResource = New-ElementLikeProject -Document $Document -Name "FormResources"
    $formResource.SetAttribute("Include", $DfmRelativePath)

    [void]$ItemGroup.AppendChild($Document.CreateWhitespace("`r`n        "))
    [void]$ItemGroup.AppendChild($formResource)
}


function Get-CbprojVirtualFolders {
    param(
        [Parameter(Mandatory = $true)]
        [System.Xml.XmlDocument]$Document
    )

    $virtualFoldersRoot = $Document.SelectSingleNode(
        "//*[local-name()='ProjectExtensions']//*[local-name()='VFOLDERS']"
    )

    if ($null -eq $virtualFoldersRoot) {
        return
    }

    function Read-VirtualFolderNode {
        param(
            [Parameter(Mandatory = $true)]
            [System.Xml.XmlNode]$ParentNode,

            [AllowEmptyString()]
            [string]$ParentPath = ""
        )

        foreach ($child in $ParentNode.ChildNodes) {
            if (
                $child.NodeType -ne [System.Xml.XmlNodeType]::Element -or
                $child.LocalName -ne "VFOLDER"
            ) {
                continue
            }

            $name = $child.GetAttribute("name").Trim()
            $id = $child.GetAttribute("ID").Trim()

            if (
                [string]::IsNullOrWhiteSpace($name) -or
                [string]::IsNullOrWhiteSpace($id)
            ) {
                continue
            }

            $virtualPath = if ([string]::IsNullOrWhiteSpace($ParentPath)) {
                $name
            }
            else {
                "$ParentPath\$name"
            }

            [PSCustomObject]@{
                Path = $virtualPath.Trim("\")
                Name = $name
                ID = $id
            }

            Read-VirtualFolderNode `
                -ParentNode $child `
                -ParentPath $virtualPath
        }
    }

    Read-VirtualFolderNode `
        -ParentNode $virtualFoldersRoot `
        -ParentPath ""
}

function Find-CbprojVirtualFolderForFile {
    param(
        [Parameter(Mandatory = $true)]
        [System.Xml.XmlDocument]$Document,

        [Parameter(Mandatory = $true)]
        [string]$ProjectDirectory,

        [Parameter(Mandatory = $true)]
        [string]$FilePath
    )

    $physicalDirectory = Split-Path -Parent ([System.IO.Path]::GetFullPath($FilePath))

    if (
        [string]::IsNullOrWhiteSpace($physicalDirectory) -or
        $physicalDirectory.TrimEnd("\") -ieq $ProjectDirectory.TrimEnd("\")
    ) {
        return $null
    }

    $relativeDirectory = Get-RelativePathCompat `
        -BasePath $ProjectDirectory `
        -TargetPath $physicalDirectory

    $relativeDirectory = $relativeDirectory.Replace("/", "\").Trim("\")

    if (
        [string]::IsNullOrWhiteSpace($relativeDirectory) -or
        $relativeDirectory -eq "."
    ) {
        return $null
    }

    $virtualFolders = @(Get-CbprojVirtualFolders -Document $Document)

    if ($virtualFolders.Count -eq 0) {
        return $null
    }

    # O casamento é pelo caminho virtual completo, não apenas pelo último nome.
    #
    # Exemplos:
    #   RotinasSistemas
    #   RotinasSistemas\SDSuperEstrutura
    #
    # Isso evita escolher o GUID errado caso existam VFOLDERs homônimas
    # em ramos diferentes do projeto.
    return (
        $virtualFolders |
            Where-Object {
                $_.Path.TrimEnd("\") -ieq $relativeDirectory.TrimEnd("\")
            } |
            Select-Object -First 1
    )
}

function Set-ProjectItemVirtualFolder {
    param(
        [Parameter(Mandatory = $true)]
        [System.Xml.XmlDocument]$Document,

        [Parameter(Mandatory = $true)]
        [System.Xml.XmlElement]$ProjectItemNode,

        [Parameter(Mandatory = $true)]
        [string]$VirtualFolderId
    )

    $virtualFolderNode = $ProjectItemNode.SelectSingleNode(
        "./*[local-name()='VirtualFolder']"
    )

    if ($null -ne $virtualFolderNode) {
        if ($virtualFolderNode.InnerText.Trim() -ieq $VirtualFolderId.Trim()) {
            return $false
        }

        $virtualFolderNode.InnerText = $VirtualFolderId
        return $true
    }

    $virtualFolderNode = New-ElementLikeProject `
        -Document $Document `
        -Name "VirtualFolder"

    $virtualFolderNode.InnerText = $VirtualFolderId

    $firstElement = $null

    foreach ($child in $ProjectItemNode.ChildNodes) {
        if ($child.NodeType -eq [System.Xml.XmlNodeType]::Element) {
            $firstElement = $child
            break
        }
    }

    if ($null -ne $firstElement) {
        [void]$ProjectItemNode.InsertBefore(
            $Document.CreateWhitespace("`r`n      "),
            $firstElement
        )

        [void]$ProjectItemNode.InsertBefore(
            $virtualFolderNode,
            $firstElement
        )
    }
    else {
        [void]$ProjectItemNode.AppendChild(
            $Document.CreateWhitespace("`r`n      ")
        )

        [void]$ProjectItemNode.AppendChild($virtualFolderNode)

        [void]$ProjectItemNode.AppendChild(
            $Document.CreateWhitespace("`r`n    ")
        )
    }

    return $true
}

function Resolve-ProjectItemPhysicalPath {
    param(
        [Parameter(Mandatory = $true)][string]$Include,
        [Parameter(Mandatory = $true)][string]$ProjectDirectory
    )

    if ($Include -match '\$\(') {
        return $null
    }

    if ([System.IO.Path]::IsPathRooted($Include)) {
        return [System.IO.Path]::GetFullPath($Include)
    }

    return [System.IO.Path]::GetFullPath((Join-Path $ProjectDirectory $Include))
}

function Find-ProjectItemNodeForFile {
    param(
        [Parameter(Mandatory = $true)][System.Xml.XmlDocument]$Document,
        [Parameter(Mandatory = $true)][string]$ProjectDirectory,
        [Parameter(Mandatory = $true)][string]$FilePath,
        [string[]]$ItemTypes = @("CppCompile", "None")
    )

    $target = [System.IO.Path]::GetFullPath($FilePath)

    foreach ($itemType in $ItemTypes) {
        foreach ($node in @($Document.SelectNodes("//*[local-name()='$itemType'][@Include]"))) {
            $include = $node.GetAttribute("Include")
            $physical = Resolve-ProjectItemPhysicalPath `
                -Include $include `
                -ProjectDirectory $ProjectDirectory

            if ($null -ne $physical -and $physical -ieq $target) {
                return $node
            }
        }
    }

    return $null
}

function Find-CaseSensitiveSiblingFile {
    param(
        [Parameter(Mandatory = $true)][string]$FilePath,
        [Parameter(Mandatory = $true)][string[]]$Extensions
    )

    $directory = Split-Path -Parent ([System.IO.Path]::GetFullPath($FilePath))
    $baseName = [System.IO.Path]::GetFileNameWithoutExtension($FilePath)

    if (-not (Test-Path -LiteralPath $directory -PathType Container)) {
        return $null
    }

    $files = @(
        Get-ChildItem -LiteralPath $directory -File -ErrorAction SilentlyContinue
    )

    foreach ($extension in $Extensions) {
        foreach ($candidate in $files) {
            # O nome-base é propositalmente case-sensitive.
            # CmdUtils.cpp casa com CmdUtils.h, mas NÃO com cmdutils.h.
            if (
                [System.IO.Path]::GetFileNameWithoutExtension($candidate.Name) -ceq $baseName -and
                $candidate.Extension -ieq $extension
            ) {
                return $candidate.FullName
            }
        }
    }

    return $null
}

function Test-CppBuilderUnitHeaderGuard {
    param(
        [Parameter(Mandatory = $true)][string]$HeaderPath,
        [Parameter(Mandatory = $true)][string]$CppPath
    )

    $baseName = [System.IO.Path]::GetFileNameWithoutExtension($CppPath)
    $expectedGuard = "${baseName}H"

    try {
        $headerLines = @(
            Get-Content -LiteralPath $HeaderPath -TotalCount 160 -ErrorAction Stop
        )
    }
    catch {
        return [PSCustomObject]@{
            IsValid = $false
            ExpectedGuard = $expectedGuard
        }
    }

    $hasIfndef = $false
    $hasDefine = $false

    foreach ($line in $headerLines) {
        if ($line -cmatch ('^\s*#\s*ifndef\s+' + [regex]::Escape($expectedGuard) + '\s*(?://.*)?$')) {
            $hasIfndef = $true
        }

        if ($line -cmatch ('^\s*#\s*define\s+' + [regex]::Escape($expectedGuard) + '(?:\s|$)')) {
            $hasDefine = $true
        }
    }

    return [PSCustomObject]@{
        IsValid = ($hasIfndef -and $hasDefine)
        ExpectedGuard = $expectedGuard
    }
}

function Write-CppBuilderUnitHeaderGuardWarning {
    param(
        [Parameter(Mandatory = $true)][string]$HeaderPath,
        [Parameter(Mandatory = $true)][string]$CppPath
    )

    $guard = Test-CppBuilderUnitHeaderGuard `
        -HeaderPath $HeaderPath `
        -CppPath $CppPath

    if ($guard.IsValid) {
        return
    }

    $headerName = [System.IO.Path]::GetFileName($HeaderPath)

    Write-RadWarn (
        "Unit vinculada no cbproj, mas o RAD Studio pode não agrupar as guias CPP/H. " +
        "O header '$headerName' não possui o guard tradicional esperado '$($guard.ExpectedGuard)'."
    )

    Write-RadInfo (
        "Para o agrupamento clássico da IDE, use no .h: #ifndef {0}  /  #define {0}" -f `
        $guard.ExpectedGuard
    )
}

function Add-ProjectItemNodeToGroup {
    param(
        [Parameter(Mandatory = $true)][System.Xml.XmlDocument]$Document,
        [Parameter(Mandatory = $true)][System.Xml.XmlElement]$ItemGroup,
        [Parameter(Mandatory = $true)][System.Xml.XmlElement]$ItemNode
    )

    $buildConfigurationReference = $null

    foreach ($child in $ItemGroup.ChildNodes) {
        if (
            $child.NodeType -eq [System.Xml.XmlNodeType]::Element -and
            $child.LocalName -eq "BuildConfiguration"
        ) {
            $buildConfigurationReference = $child
            break
        }
    }

    if ($null -ne $buildConfigurationReference) {
        [void]$ItemGroup.InsertBefore(
            $Document.CreateWhitespace("`r`n        "),
            $buildConfigurationReference
        )

        [void]$ItemGroup.InsertBefore(
            $ItemNode,
            $buildConfigurationReference
        )
    }
    else {
        [void]$ItemGroup.AppendChild(
            $Document.CreateWhitespace("`r`n        ")
        )

        [void]$ItemGroup.AppendChild($ItemNode)
    }
}

function Remove-ProjectItemNode {
    param(
        [Parameter(Mandatory = $true)]
        [System.Xml.XmlElement]$Node
    )

    $parent = $Node.ParentNode

    if ($null -eq $parent) {
        return
    }

    $previous = $Node.PreviousSibling

    [void]$parent.RemoveChild($Node)

    if (
        $null -ne $previous -and
        $previous.NodeType -eq [System.Xml.XmlNodeType]::Whitespace
    ) {
        [void]$parent.RemoveChild($previous)
    }
}

function Ensure-CppDependentHeader {
    param(
        [Parameter(Mandatory = $true)][System.Xml.XmlDocument]$Document,
        [Parameter(Mandatory = $true)][System.Xml.XmlElement]$CppNode,
        [Parameter(Mandatory = $true)][string]$HeaderRelativePath
    )

    $dependentNode = $CppNode.SelectSingleNode(
        "./*[local-name()='DependentOn']"
    )

    if ($null -ne $dependentNode) {
        if ($dependentNode.InnerText -ceq $HeaderRelativePath) {
            return $false
        }

        $dependentNode.InnerText = $HeaderRelativePath
        return $true
    }

    $dependentNode = New-ElementLikeProject `
        -Document $Document `
        -Name "DependentOn"

    $dependentNode.InnerText = $HeaderRelativePath

    $buildOrderNode = $CppNode.SelectSingleNode(
        "./*[local-name()='BuildOrder']"
    )

    if ($null -ne $buildOrderNode) {
        [void]$CppNode.InsertBefore(
            $Document.CreateWhitespace("`r`n            "),
            $buildOrderNode
        )

        [void]$CppNode.InsertBefore(
            $dependentNode,
            $buildOrderNode
        )
    }
    else {
        [void]$CppNode.AppendChild(
            $Document.CreateWhitespace("`r`n            ")
        )

        [void]$CppNode.AppendChild($dependentNode)
    }

    return $true
}

function Remove-StandaloneHeaderItemIfPresent {
    param(
        [Parameter(Mandatory = $true)][System.Xml.XmlDocument]$Document,
        [Parameter(Mandatory = $true)][string]$ProjectDirectory,
        [Parameter(Mandatory = $true)][string]$HeaderPath
    )

    $standaloneHeaderNode = Find-ProjectItemNodeForFile `
        -Document $Document `
        -ProjectDirectory $ProjectDirectory `
        -FilePath $HeaderPath `
        -ItemTypes @("None")

    if ($null -eq $standaloneHeaderNode) {
        return $false
    }

    Remove-ProjectItemNode -Node $standaloneHeaderNode
    return $true
}

function Add-OrUpdateCppUnit {
    param(
        [Parameter(Mandatory = $true)][System.Xml.XmlDocument]$Document,
        [Parameter(Mandatory = $true)][string]$ProjectPath,
        [Parameter(Mandatory = $true)][string]$CppPath,
        [string]$HeaderPath,
        [string]$DfmPath,
        [AllowEmptyString()][string]$ExplicitVirtualFolderPath,
        [Parameter(Mandatory = $true)][ref]$Modified
    )

    $projectDirectory = Split-Path -Parent $ProjectPath
    $relativeCpp = Get-RelativePathCompat `
        -BasePath $projectDirectory `
        -TargetPath $CppPath

    $headerRelative = $null

    if (-not [string]::IsNullOrWhiteSpace($HeaderPath)) {
        if ([System.IO.Path]::GetExtension($HeaderPath) -ine ".h") {
            Throw-RadError "Uma Unit C++Builder só pode ser formada por .cpp + .h: $HeaderPath"
        }

        $cppBase = [System.IO.Path]::GetFileNameWithoutExtension($CppPath)
        $headerBase = [System.IO.Path]::GetFileNameWithoutExtension($HeaderPath)

        if ($cppBase -cne $headerBase) {
            Throw-RadError (
                "CPP e H não formam Unit case-sensitive: '{0}' <> '{1}'" -f `
                $cppBase,
                $headerBase
            )
        }

        $headerRelative = Get-RelativePathCompat `
            -BasePath $projectDirectory `
            -TargetPath $HeaderPath
    }

    $matchingVirtualFolder = Get-RequestedVirtualFolderForFile `
        -Document $Document `
        -ProjectDirectory $projectDirectory `
        -FilePath $CppPath `
        -ExplicitVirtualFolderPath $ExplicitVirtualFolderPath

    $cppNode = Find-CppNodeForFile `
        -Document $Document `
        -ProjectDirectory $projectDirectory `
        -CppPath $CppPath

    $changed = $false

    # Se o arquivo havia sido retirado da compilação por -RB, -A o restaura.
    if ($null -eq $cppNode) {
        $cppNode = Restore-CodeFileToBuildIfExcluded `
            -Document $Document `
            -ProjectDirectory $projectDirectory `
            -CppPath $CppPath

        if ($null -ne $cppNode) {
            $changed = $true
            Write-RadInfo "CPP restaurado para a compilação: $relativeCpp"
        }
    }

    if ($null -eq $cppNode) {
        $itemGroup = Get-OrCreateCppItemGroup -Document $Document

        $cppNode = New-ElementLikeProject `
            -Document $Document `
            -Name "CppCompile"

        $cppNode.SetAttribute("Include", $relativeCpp)

        if ($null -ne $matchingVirtualFolder) {
            [void](Set-ProjectItemVirtualFolder `
                -Document $Document `
                -ProjectItemNode $cppNode `
                -VirtualFolderId $matchingVirtualFolder.ID)

            Write-RadInfo (
                "Pasta virtual reaproveitada: {0} -> {1}" -f `
                $matchingVirtualFolder.Path,
                $matchingVirtualFolder.ID
            )
        }

        if (-not [string]::IsNullOrWhiteSpace($headerRelative)) {
            [void](Ensure-CppDependentHeader `
                -Document $Document `
                -CppNode $cppNode `
                -HeaderRelativePath $headerRelative)
        }

        if (
            -not [string]::IsNullOrWhiteSpace($DfmPath) -and
            (Test-Path -LiteralPath $DfmPath -PathType Leaf)
        ) {
            [void]$cppNode.AppendChild(
                $Document.CreateWhitespace("`r`n            ")
            )

            $formType = New-ElementLikeProject `
                -Document $Document `
                -Name "FormType"

            $formType.InnerText = "dfm"
            [void]$cppNode.AppendChild($formType)
        }

        [void]$cppNode.AppendChild(
            $Document.CreateWhitespace("`r`n            ")
        )

        $buildOrder = New-ElementLikeProject `
            -Document $Document `
            -Name "BuildOrder"

        $buildOrder.InnerText = [string](
            (Get-MaxBuildOrder -Document $Document) + 1
        )

        [void]$cppNode.AppendChild($buildOrder)
        [void]$cppNode.AppendChild(
            $Document.CreateWhitespace("`r`n        ")
        )

        Add-ProjectItemNodeToGroup `
            -Document $Document `
            -ItemGroup $itemGroup `
            -ItemNode $cppNode

        if (
            -not [string]::IsNullOrWhiteSpace($DfmPath) -and
            (Test-Path -LiteralPath $DfmPath -PathType Leaf)
        ) {
            $dfmRelative = Get-RelativePathCompat `
                -BasePath $projectDirectory `
                -TargetPath $DfmPath

            Ensure-FormResource `
                -Document $Document `
                -ItemGroup $itemGroup `
                -DfmRelativePath $dfmRelative `
                -ProjectDirectory $projectDirectory
        }

        $changed = $true
    }
    else {
        if ($null -ne $matchingVirtualFolder) {
            if (
                Set-ProjectItemVirtualFolder `
                    -Document $Document `
                    -ProjectItemNode $cppNode `
                    -VirtualFolderId $matchingVirtualFolder.ID
            ) {
                $changed = $true
            }
        }

        if (-not [string]::IsNullOrWhiteSpace($headerRelative)) {
            if (
                Ensure-CppDependentHeader `
                    -Document $Document `
                    -CppNode $cppNode `
                    -HeaderRelativePath $headerRelative
            ) {
                $changed = $true
            }
        }
    }

    if (-not [string]::IsNullOrWhiteSpace($HeaderPath)) {
        Write-CppBuilderUnitHeaderGuardWarning `
            -HeaderPath $HeaderPath `
            -CppPath $CppPath

        if (
            Remove-StandaloneHeaderItemIfPresent `
                -Document $Document `
                -ProjectDirectory $projectDirectory `
                -HeaderPath $HeaderPath
        ) {
            $changed = $true
        }
    }

    if ($changed) {
        $Modified.Value = $true

        if (-not [string]::IsNullOrWhiteSpace($HeaderPath)) {
            Write-RadOk (
                "Unit C++ cadastrada/atualizada: {0} + {1}" -f `
                $relativeCpp,
                $headerRelative
            )
        }
        else {
            Write-RadOk "CPP cadastrado/atualizado: $relativeCpp"
        }
    }
    else {
        if (-not [string]::IsNullOrWhiteSpace($HeaderPath)) {
            Write-RadWarn (
                "Unit já cadastrada no cbproj: {0} + {1}" -f `
                $relativeCpp,
                $headerRelative
            )
        }
        else {
            Write-RadWarn "CPP já cadastrado no cbproj: $relativeCpp"
        }
    }
}
function Add-OrUpdateStandaloneHeader {
    param(
        [Parameter(Mandatory = $true)][System.Xml.XmlDocument]$Document,
        [Parameter(Mandatory = $true)][string]$ProjectPath,
        [Parameter(Mandatory = $true)][string]$HeaderPath,
        [AllowEmptyString()][string]$ExplicitVirtualFolderPath,
        [Parameter(Mandatory = $true)][ref]$Modified
    )

    $projectDirectory = Split-Path -Parent $ProjectPath
    $relativeHeader = Get-RelativePathCompat `
        -BasePath $projectDirectory `
        -TargetPath $HeaderPath

    $matchingVirtualFolder = Get-RequestedVirtualFolderForFile `
        -Document $Document `
        -ProjectDirectory $projectDirectory `
        -FilePath $HeaderPath `
        -ExplicitVirtualFolderPath $ExplicitVirtualFolderPath

    $existingNode = Find-ProjectItemNodeForFile `
        -Document $Document `
        -ProjectDirectory $projectDirectory `
        -FilePath $HeaderPath `
        -ItemTypes @("None")

    if ($null -ne $existingNode) {
        $changed = $false

        if ($null -ne $matchingVirtualFolder) {
            $changed = Set-ProjectItemVirtualFolder `
                -Document $Document `
                -ProjectItemNode $existingNode `
                -VirtualFolderId $matchingVirtualFolder.ID
        }

        if ($changed) {
            $Modified.Value = $true

            Write-RadOk (
                "Header já cadastrado; pasta virtual corrigida: {0}" -f `
                $relativeHeader
            )
        }
        else {
            Write-RadWarn "Header já cadastrado no cbproj: $relativeHeader"
        }

        return
    }

    $itemGroup = Get-OrCreateCppItemGroup -Document $Document

    $headerNode = New-ElementLikeProject `
        -Document $Document `
        -Name "None"

    $headerNode.SetAttribute("Include", $relativeHeader)

    if ($null -ne $matchingVirtualFolder) {
        [void](Set-ProjectItemVirtualFolder `
            -Document $Document `
            -ProjectItemNode $headerNode `
            -VirtualFolderId $matchingVirtualFolder.ID)

        Write-RadInfo (
            "Pasta virtual reaproveitada: {0} -> {1}" -f `
            $matchingVirtualFolder.Path,
            $matchingVirtualFolder.ID
        )
    }

    [void]$headerNode.AppendChild(
        $Document.CreateWhitespace("`r`n            ")
    )

    $buildOrder = New-ElementLikeProject `
        -Document $Document `
        -Name "BuildOrder"

    $buildOrder.InnerText = [string](
        (Get-MaxBuildOrder -Document $Document) + 1
    )

    [void]$headerNode.AppendChild($buildOrder)
    [void]$headerNode.AppendChild(
        $Document.CreateWhitespace("`r`n        ")
    )

    Add-ProjectItemNodeToGroup `
        -Document $Document `
        -ItemGroup $itemGroup `
        -ItemNode $headerNode

    $Modified.Value = $true
    Write-RadOk "Header individual adicionado ao cbproj: $relativeHeader"
}


function Get-EffectiveCbprojPropertyValue {
    param(
        [Parameter(Mandatory = $true)][System.Xml.XmlDocument]$Document,
        [Parameter(Mandatory = $true)][string]$PropertyName,
        [Parameter(Mandatory = $true)][string]$Platform,
        [Parameter(Mandatory = $true)][string]$Config
    )

    $configKey = Get-BuildConfigurationKey `
        -Document $Document `
        -Config $Config

    $bestValue = $null
    $bestScore = -1
    $bestIndex = -1
    $index = 0

    foreach ($node in @(
        $Document.SelectNodes(
            "/*[local-name()='Project']/*[local-name()='PropertyGroup']/*[local-name()='$PropertyName']"
        )
    )) {
        $index++

        $parent = $node.ParentNode
        $parentCondition = if (
            $null -ne $parent -and
            $parent.HasAttribute("Condition")
        ) {
            $parent.GetAttribute("Condition")
        }
        else {
            ""
        }

        $nodeCondition = if ($node.HasAttribute("Condition")) {
            $node.GetAttribute("Condition")
        }
        else {
            ""
        }

        $condition = ($parentCondition + " " + $nodeCondition).Trim()
        $score = 0
        $applicable = $true

        if ([string]::IsNullOrWhiteSpace($condition)) {
            $score = 1
        }
        else {
            $conditionLower = $condition.ToLowerInvariant()

            if (-not [string]::IsNullOrWhiteSpace($configKey)) {
                $specificToken = '$(' + $configKey + '_' + $Platform + ')'
                $configToken = '$(' + $configKey + ')'

                if (
                    $condition.IndexOf(
                        $specificToken,
                        [System.StringComparison]::OrdinalIgnoreCase
                    ) -ge 0
                ) {
                    $score += 100
                }
                elseif (
                    $condition.IndexOf(
                        $configToken,
                        [System.StringComparison]::OrdinalIgnoreCase
                    ) -ge 0
                ) {
                    $score += 70
                }
                elseif ($conditionLower -match '\$\(cfg_[^)]+\)') {
                    $applicable = $false
                }
            }

            if ($applicable -and $conditionLower.Contains('$(platform)')) {
                if (
                    $condition.IndexOf(
                        $Platform,
                        [System.StringComparison]::OrdinalIgnoreCase
                    ) -ge 0
                ) {
                    $score += 20
                }
                else {
                    $applicable = $false
                }
            }

            if ($applicable -and $conditionLower.Contains('$(config)')) {
                if (
                    $condition.IndexOf(
                        $Config,
                        [System.StringComparison]::OrdinalIgnoreCase
                    ) -ge 0
                ) {
                    $score += 20
                }
                else {
                    $applicable = $false
                }
            }

            if ($applicable -and $score -eq 0) {
                $score = 2
            }
        }

        if (-not $applicable) {
            continue
        }

        if (
            $score -gt $bestScore -or
            ($score -eq $bestScore -and $index -gt $bestIndex)
        ) {
            $bestValue = $node.InnerText
            $bestScore = $score
            $bestIndex = $index
        }
    }

    if ($null -eq $bestValue) {
        return $null
    }

    return $bestValue.Trim()
}

function Expand-CbprojValue {
    param(
        [AllowEmptyString()][string]$Value,
        [Parameter(Mandatory = $true)][string]$ProjectDirectory,
        [Parameter(Mandatory = $true)][string]$Platform,
        [Parameter(Mandatory = $true)][string]$Config
    )

    if ([string]::IsNullOrWhiteSpace($Value)) {
        return $Value
    }

    $result = $Value
    $projectDirectoryWithSlash = $ProjectDirectory.TrimEnd("\") + "\"

    $known = @{
        "PROJECTDIR" = $projectDirectoryWithSlash
        "PROJECT_DIR" = $projectDirectoryWithSlash
        "MSBuildProjectDirectory" = $ProjectDirectory
        "Platform" = $Platform
        "Config" = $Config
        "BDS" = $env:BDS
        "BDSBIN" = if ([string]::IsNullOrWhiteSpace($env:BDS)) {
            $null
        }
        else {
            Join-Path $env:BDS "bin"
        }
        "BDSLIB" = if ([string]::IsNullOrWhiteSpace($env:BDS)) {
            $null
        }
        else {
            Join-Path $env:BDS "lib"
        }
    }

    foreach ($name in $known.Keys) {
        $replacement = [string]$known[$name]

        if ([string]::IsNullOrWhiteSpace($replacement)) {
            continue
        }

        $result = $result.Replace(
            '$(' + $name + ')',
            $replacement,
            [System.StringComparison]::OrdinalIgnoreCase
        )
    }

    $result = [regex]::Replace(
        $result,
        '\$\(([A-Za-z_][A-Za-z0-9_]*)\)',
        {
            param($match)

            $environmentValue = [Environment]::GetEnvironmentVariable(
                $match.Groups[1].Value
            )

            if ([string]::IsNullOrWhiteSpace($environmentValue)) {
                return $match.Value
            }

            return $environmentValue
        }
    )

    return $result
}

function Resolve-CbprojDirectoryValue {
    param(
        [AllowEmptyString()][string]$Value,
        [Parameter(Mandatory = $true)][string]$ProjectDirectory,
        [Parameter(Mandatory = $true)][string]$Platform,
        [Parameter(Mandatory = $true)][string]$Config
    )

    if ([string]::IsNullOrWhiteSpace($Value)) {
        return $null
    }

    $expanded = Expand-CbprojValue `
        -Value $Value `
        -ProjectDirectory $ProjectDirectory `
        -Platform $Platform `
        -Config $Config

    if (
        [string]::IsNullOrWhiteSpace($expanded) -or
        $expanded.Contains('$(')
    ) {
        return $null
    }

    $expanded = $expanded.Trim().Trim('"')

    try {
        if ([System.IO.Path]::IsPathRooted($expanded)) {
            return [System.IO.Path]::GetFullPath($expanded)
        }

        return [System.IO.Path]::GetFullPath(
            (Join-Path $ProjectDirectory $expanded)
        )
    }
    catch {
        return $null
    }
}

function Get-DelphiCompilerForPlatform {
    param(
        [Parameter(Mandatory = $true)][string]$Platform
    )

    switch -Regex ($Platform) {
        '^(?i:Win32)$' {
            return [PSCustomObject]@{
                Executable = "dcc32.exe"
                ExtraArguments = @()
                ObjectExtensions = @(".obj")
            }
        }

        '^(?i:Win64)$' {
            return [PSCustomObject]@{
                Executable = "dcc64.exe"
                ExtraArguments = @()
                ObjectExtensions = @(".o", ".obj")
            }
        }

        '^(?i:Win64x|Win64Modern)$' {
            return [PSCustomObject]@{
                Executable = "dcc64.exe"
                ExtraArguments = @("-jf:coffi")
                ObjectExtensions = @(".obj", ".o")
            }
        }

        '^(?i:Linux64)$' {
            return [PSCustomObject]@{
                Executable = "dcclinux64.exe"
                ExtraArguments = @()
                ObjectExtensions = @(".o")
            }
        }

        '^(?i:OSX64)$' {
            return [PSCustomObject]@{
                Executable = "dccosx64.exe"
                ExtraArguments = @()
                ObjectExtensions = @(".o")
            }
        }

        '^(?i:OSXARM64)$' {
            return [PSCustomObject]@{
                Executable = "dccosxarm64.exe"
                ExtraArguments = @()
                ObjectExtensions = @(".o")
            }
        }

        '^(?i:Android)$' {
            return [PSCustomObject]@{
                Executable = "dccaarm.exe"
                ExtraArguments = @()
                ObjectExtensions = @(".o")
            }
        }

        '^(?i:Android64)$' {
            return [PSCustomObject]@{
                Executable = "dccaarm64.exe"
                ExtraArguments = @()
                ObjectExtensions = @(".o")
            }
        }

        '^(?i:iOSDevice64)$' {
            return [PSCustomObject]@{
                Executable = "dcciosarm64.exe"
                ExtraArguments = @()
                ObjectExtensions = @(".o")
            }
        }

        '^(?i:iOSSimulator64|iOSSimARM64)$' {
            return [PSCustomObject]@{
                Executable = "dcciossimarm64.exe"
                ExtraArguments = @()
                ObjectExtensions = @(".o")
            }
        }

        default {
            Throw-RadError (
                "Não há mapeamento de Delphi compiler para a Platform '{0}'." -f `
                $Platform
            )
        }
    }
}

function Get-RegisteredDelphiUnits {
    param(
        [Parameter(Mandatory = $true)][System.Xml.XmlDocument]$Document,
        [Parameter(Mandatory = $true)][string]$ProjectDirectory
    )

    $result = New-Object System.Collections.Generic.List[object]

    foreach ($node in @(
        $Document.SelectNodes(
            "//*[local-name()='DelphiCompile' or local-name()='DCCReference'][@Include]"
        )
    )) {
        $include = $node.GetAttribute("Include")

        if (
            [string]::IsNullOrWhiteSpace($include) -or
            [System.IO.Path]::GetExtension($include) -ine ".pas"
        ) {
            continue
        }

        $physical = Resolve-ProjectItemPhysicalPath `
            -Include $include `
            -ProjectDirectory $ProjectDirectory

        if (
            $null -eq $physical -or
            -not (Test-Path -LiteralPath $physical -PathType Leaf)
        ) {
            continue
        }

        $buildOrderNode = $node.SelectSingleNode(
            "./*[local-name()='BuildOrder']"
        )

        $buildOrder = 2147483647

        if ($null -ne $buildOrderNode) {
            [void][int]::TryParse(
                $buildOrderNode.InnerText.Trim(),
                [ref]$buildOrder
            )
        }

        $result.Add([PSCustomObject]@{
            Node = $node
            Include = $include
            PhysicalPath = $physical
            BuildOrder = $buildOrder
        })
    }

    return @(
        $result.ToArray() |
            Sort-Object BuildOrder, Include
    )
}

function Find-DelphiProjectNodeForFile {
    param(
        [Parameter(Mandatory = $true)][System.Xml.XmlDocument]$Document,
        [Parameter(Mandatory = $true)][string]$ProjectDirectory,
        [Parameter(Mandatory = $true)][string]$PasPath
    )

    $fullPas = [System.IO.Path]::GetFullPath($PasPath)

    foreach ($node in @(
        $Document.SelectNodes(
            "//*[local-name()='DelphiCompile' or local-name()='DCCReference'][@Include]"
        )
    )) {
        $include = $node.GetAttribute("Include")

        if ([System.IO.Path]::GetExtension($include) -ine ".pas") {
            continue
        }

        $physical = Resolve-ProjectItemPhysicalPath `
            -Include $include `
            -ProjectDirectory $ProjectDirectory

        if (
            $null -ne $physical -and
            $physical -ieq $fullPas
        ) {
            return $node
        }
    }

    return $null
}

function Add-OrUpdateDelphiPascalFile {
    param(
        [Parameter(Mandatory = $true)][System.Xml.XmlDocument]$Document,
        [Parameter(Mandatory = $true)][string]$ProjectPath,
        [Parameter(Mandatory = $true)][string]$PasPath,
        [AllowEmptyString()][string]$ExplicitVirtualFolderPath,
        [Parameter(Mandatory = $true)][ref]$Modified
    )

    $projectDirectory = Split-Path -Parent $ProjectPath
    $fullPas = [System.IO.Path]::GetFullPath($PasPath)

    $existing = Find-DelphiProjectNodeForFile `
        -Document $Document `
        -ProjectDirectory $projectDirectory `
        -PasPath $fullPas

    $matchingVirtualFolder = Get-RequestedVirtualFolderForFile `
        -Document $Document `
        -ProjectDirectory $projectDirectory `
        -FilePath $fullPas `
        -ExplicitVirtualFolderPath $ExplicitVirtualFolderPath

    if ($null -ne $existing) {
        if ($null -ne $matchingVirtualFolder) {
            if (
                Set-ProjectItemVirtualFolder `
                    -Document $Document `
                    -ProjectItemNode $existing `
                    -VirtualFolderId $matchingVirtualFolder.ID
            ) {
                $Modified.Value = $true
                Write-RadOk (
                    "Delphi .pas já cadastrado; pasta virtual corrigida: {0}" -f `
                    $existing.GetAttribute("Include")
                )
            }
            else {
                Write-RadWarn (
                    "Delphi .pas já cadastrado no cbproj: {0}" -f `
                    $existing.GetAttribute("Include")
                )
            }
        }
        else {
            Write-RadWarn (
                "Delphi .pas já cadastrado no cbproj: {0}" -f `
                $existing.GetAttribute("Include")
            )
        }

        return
    }

    # Se estava apenas como None, remove a entrada visual passiva antes de
    # cadastrar como DelphiCompile.
    $noneNode = Find-ProjectItemNodeForFile `
        -Document $Document `
        -ProjectDirectory $projectDirectory `
        -FilePath $fullPas `
        -ItemTypes @("None")

    if ($null -ne $noneNode) {
        Remove-ProjectItemNode -Node $noneNode
    }

    $relativePas = (
        Get-RelativePathCompat `
            -BasePath $projectDirectory `
            -TargetPath $fullPas
    ).Replace("/", "\")

    $itemGroup = Get-OrCreateCppItemGroup -Document $Document
    $pasNode = New-ElementLikeProject `
        -Document $Document `
        -Name "DelphiCompile"

    $pasNode.SetAttribute("Include", $relativePas)

    if ($null -ne $matchingVirtualFolder) {
        [void](Set-ProjectItemVirtualFolder `
            -Document $Document `
            -ProjectItemNode $pasNode `
            -VirtualFolderId $matchingVirtualFolder.ID)
    }

    [void]$pasNode.AppendChild(
        $Document.CreateWhitespace("`r`n            ")
    )

    $buildOrderNode = New-ElementLikeProject `
        -Document $Document `
        -Name "BuildOrder"

    $buildOrderNode.InnerText = [string](
        (Get-MaxBuildOrder -Document $Document) + 1
    )

    [void]$pasNode.AppendChild($buildOrderNode)
    [void]$pasNode.AppendChild(
        $Document.CreateWhitespace("`r`n        ")
    )

    Add-ProjectItemNodeToGroup `
        -Document $Document `
        -ItemGroup $itemGroup `
        -ItemNode $pasNode

    $Modified.Value = $true
    Write-RadOk "Delphi .pas adicionado como DelphiCompile: $relativePas"
}

function Get-DelphiInteropOutputDirectories {
    param(
        [Parameter(Mandatory = $true)][System.Xml.XmlDocument]$Document,
        [Parameter(Mandatory = $true)][string]$ProjectPath,
        [Parameter(Mandatory = $true)][string]$Platform,
        [Parameter(Mandatory = $true)][string]$Config,
        [Parameter(Mandatory = $true)][string]$PasPath
    )

    $projectDirectory = Split-Path -Parent $ProjectPath
    $pasDirectory = Split-Path -Parent $PasPath

    $finalOutputRaw = Get-EffectiveCbprojPropertyValue `
        -Document $Document `
        -PropertyName "FinalOutputDir" `
        -Platform $Platform `
        -Config $Config

    $targetDirectory = Resolve-CbprojDirectoryValue `
        -Value $finalOutputRaw `
        -ProjectDirectory $projectDirectory `
        -Platform $Platform `
        -Config $Config

    if ([string]::IsNullOrWhiteSpace($targetDirectory)) {
        $targetDirectory = Join-Path `
            $projectDirectory `
            (Join-Path $Platform $Config)
    }

    $hppRaw = Get-EffectiveCbprojPropertyValue `
        -Document $Document `
        -PropertyName "DCC_HppOutput" `
        -Platform $Platform `
        -Config $Config

    $hppDirectory = Resolve-CbprojDirectoryValue `
        -Value $hppRaw `
        -ProjectDirectory $projectDirectory `
        -Platform $Platform `
        -Config $Config

    if ([string]::IsNullOrWhiteSpace($hppDirectory)) {
        # Sem diretório explícito no cbproj, mantém o HPP ao lado do .pas.
        $hppDirectory = $pasDirectory
    }

    New-Item `
        -ItemType Directory `
        -Path $targetDirectory `
        -Force |
        Out-Null

    New-Item `
        -ItemType Directory `
        -Path $hppDirectory `
        -Force |
        Out-Null

    return [PSCustomObject]@{
        TargetDirectory = [System.IO.Path]::GetFullPath($targetDirectory)
        HppDirectory = [System.IO.Path]::GetFullPath($hppDirectory)
    }
}

function Get-DelphiInteropSearchPaths {
    param(
        [Parameter(Mandatory = $true)][System.Xml.XmlDocument]$Document,
        [Parameter(Mandatory = $true)][string]$ProjectPath,
        [Parameter(Mandatory = $true)][string]$Platform,
        [Parameter(Mandatory = $true)][string]$Config,
        [Parameter(Mandatory = $true)][string]$PasPath,
        [Parameter(Mandatory = $true)][string]$PropertyName
    )

    $projectDirectory = Split-Path -Parent $ProjectPath
    $paths = New-Object System.Collections.Generic.List[string]

    function Add-PathIfUsable {
        param([AllowEmptyString()][string]$Candidate)

        if ([string]::IsNullOrWhiteSpace($Candidate)) {
            return
        }

        $candidateTrimmed = $Candidate.Trim().Trim('"')

        if (
            [string]::IsNullOrWhiteSpace($candidateTrimmed) -or
            $candidateTrimmed.Contains('$(')
        ) {
            return
        }

        try {
            $fullPath = if (
                [System.IO.Path]::IsPathRooted($candidateTrimmed)
            ) {
                [System.IO.Path]::GetFullPath($candidateTrimmed)
            }
            else {
                [System.IO.Path]::GetFullPath(
                    (Join-Path $projectDirectory $candidateTrimmed)
                )
            }

            if (-not ($paths -icontains $fullPath)) {
                $paths.Add($fullPath)
            }
        }
        catch {
        }
    }

    Add-PathIfUsable -Candidate $projectDirectory
    Add-PathIfUsable -Candidate (Split-Path -Parent $PasPath)

    foreach ($unit in @(
        Get-RegisteredDelphiUnits `
            -Document $Document `
            -ProjectDirectory $projectDirectory
    )) {
        Add-PathIfUsable -Candidate (
            Split-Path -Parent $unit.PhysicalPath
        )
    }

    $raw = Get-EffectiveCbprojPropertyValue `
        -Document $Document `
        -PropertyName $PropertyName `
        -Platform $Platform `
        -Config $Config

    if (-not [string]::IsNullOrWhiteSpace($raw)) {
        $expanded = Expand-CbprojValue `
            -Value $raw `
            -ProjectDirectory $projectDirectory `
            -Platform $Platform `
            -Config $Config

        # Remove auto-referência típica: $(DCC_UnitSearchPath), etc.
        $expanded = $expanded.Replace(
            '$(' + $PropertyName + ')',
            "",
            [System.StringComparison]::OrdinalIgnoreCase
        )

        foreach ($part in $expanded.Split(";")) {
            Add-PathIfUsable -Candidate $part
        }
    }

    return $paths.ToArray()
}

function Find-GeneratedDelphiHpp {
    param(
        [Parameter(Mandatory = $true)][string]$HppDirectory,
        [Parameter(Mandatory = $true)][string]$PasPath
    )

    $baseName = [System.IO.Path]::GetFileNameWithoutExtension($PasPath)

    return (
        Get-ChildItem `
            -LiteralPath $HppDirectory `
            -File `
            -Filter "*.hpp" `
            -ErrorAction SilentlyContinue |
            Where-Object {
                [System.IO.Path]::GetFileNameWithoutExtension($_.Name) -ceq $baseName
            } |
            Sort-Object LastWriteTime -Descending |
            Select-Object -ExpandProperty FullName -First 1
    )
}

function Ensure-GeneratedDelphiObjectInTarget {
    param(
        [Parameter(Mandatory = $true)][string]$PasPath,
        [Parameter(Mandatory = $true)][string]$TargetDirectory,
        [Parameter(Mandatory = $true)][string]$HppDirectory,
        [Parameter(Mandatory = $true)][string[]]$ObjectExtensions
    )

    $baseName = [System.IO.Path]::GetFileNameWithoutExtension($PasPath)
    $pasDirectory = Split-Path -Parent $PasPath

    foreach ($extension in $ObjectExtensions) {
        $targetObject = Join-Path `
            $TargetDirectory `
            ($baseName + $extension)

        if (Test-Path -LiteralPath $targetObject -PathType Leaf) {
            return $targetObject
        }
    }

    # Fallback para versões antigas do DCC que eventualmente ignorarem -NO
    # para uma Unit individual: procura perto do PAS/HPP/projeto e move.
    $searchDirectories = @(
        $pasDirectory,
        $HppDirectory
    ) | Select-Object -Unique

    foreach ($directory in $searchDirectories) {
        if (-not (Test-Path -LiteralPath $directory -PathType Container)) {
            continue
        }

        foreach ($extension in $ObjectExtensions) {
            $candidate = Join-Path `
                $directory `
                ($baseName + $extension)

            if (-not (Test-Path -LiteralPath $candidate -PathType Leaf)) {
                continue
            }

            $destination = Join-Path `
                $TargetDirectory `
                ([System.IO.Path]::GetFileName($candidate))

            if ($candidate -ine $destination) {
                Move-Item `
                    -LiteralPath $candidate `
                    -Destination $destination `
                    -Force

                Write-RadInfo (
                    "Objeto Delphi movido para o target: {0}" -f `
                    $destination
                )
            }

            return $destination
        }
    }

    return $null
}

function Invoke-DelphiInteropCompile {
    param(
        [Parameter(Mandatory = $true)][System.Xml.XmlDocument]$Document,
        [Parameter(Mandatory = $true)][string]$ProjectPath,
        [Parameter(Mandatory = $true)][string]$Platform,
        [Parameter(Mandatory = $true)][string]$Config,
        [Parameter(Mandatory = $true)][string]$PasPath
    )

    $projectDirectory = Split-Path -Parent $ProjectPath
    $fullPas = [System.IO.Path]::GetFullPath($PasPath)

    if (-not (Test-Path -LiteralPath $fullPas -PathType Leaf)) {
        Throw-RadError "Unit Delphi não existe: $fullPas"
    }

    $compilerInfo = Get-DelphiCompilerForPlatform `
        -Platform $Platform

    $compilerCommand = Get-Command `
        $compilerInfo.Executable `
        -ErrorAction SilentlyContinue

    if ($null -eq $compilerCommand) {
        Throw-RadError @"
O projeto contém código Delphi, mas o compiler necessário para '$Platform'
não foi encontrado na instalação RAD Studio selecionada:

  $($compilerInfo.Executable)

Unit:
  $fullPas
"@
    }

    $outputs = Get-DelphiInteropOutputDirectories `
        -Document $Document `
        -ProjectPath $ProjectPath `
        -Platform $Platform `
        -Config $Config `
        -PasPath $fullPas

    $unitPaths = @(
        Get-DelphiInteropSearchPaths `
            -Document $Document `
            -ProjectPath $ProjectPath `
            -Platform $Platform `
            -Config $Config `
            -PasPath $fullPas `
            -PropertyName "DCC_UnitSearchPath"
    )

    $includePaths = @(
        Get-DelphiInteropSearchPaths `
            -Document $Document `
            -ProjectPath $ProjectPath `
            -Platform $Platform `
            -Config $Config `
            -PasPath $fullPas `
            -PropertyName "DCC_IncludePath"
    )

    $resourcePaths = @(
        Get-DelphiInteropSearchPaths `
            -Document $Document `
            -ProjectPath $ProjectPath `
            -Platform $Platform `
            -Config $Config `
            -PasPath $fullPas `
            -PropertyName "DCC_ResourcePath"
    )

    $arguments = New-Object System.Collections.Generic.List[string]

    # Oficial para .pas individual consumido por C++Builder:
    # C++ obj + HPP + namespace + export.
    $arguments.Add("-JPHNE")

    foreach ($extra in @($compilerInfo.ExtraArguments)) {
        $arguments.Add([string]$extra)
    }

    $arguments.Add("-NH$($outputs.HppDirectory)")
    $arguments.Add("-NO$($outputs.TargetDirectory)")
    $arguments.Add("-NU$($outputs.TargetDirectory)")

    if ($unitPaths.Count -gt 0) {
        $arguments.Add("-U$($unitPaths -join ';')")
    }

    if ($includePaths.Count -gt 0) {
        $arguments.Add("-I$($includePaths -join ';')")
    }

    if ($resourcePaths.Count -gt 0) {
        $arguments.Add("-R$($resourcePaths -join ';')")
    }

    $namespace = Get-EffectiveCbprojPropertyValue `
        -Document $Document `
        -PropertyName "DCC_Namespace" `
        -Platform $Platform `
        -Config $Config

    if (-not [string]::IsNullOrWhiteSpace($namespace)) {
        $namespace = Expand-CbprojValue `
            -Value $namespace `
            -ProjectDirectory $projectDirectory `
            -Platform $Platform `
            -Config $Config

        $namespace = $namespace.Replace(
            '$(DCC_Namespace)',
            "",
            [System.StringComparison]::OrdinalIgnoreCase
        ).Trim("; ")

        if (-not [string]::IsNullOrWhiteSpace($namespace)) {
            $arguments.Add("-NS$namespace")
        }
    }

    $defines = Get-EffectiveCbprojPropertyValue `
        -Document $Document `
        -PropertyName "DCC_Define" `
        -Platform $Platform `
        -Config $Config

    if (-not [string]::IsNullOrWhiteSpace($defines)) {
        $defines = Expand-CbprojValue `
            -Value $defines `
            -ProjectDirectory $projectDirectory `
            -Platform $Platform `
            -Config $Config

        $defines = $defines.Replace(
            '$(DCC_Define)',
            "",
            [System.StringComparison]::OrdinalIgnoreCase
        ).Trim("; ")

        if (-not [string]::IsNullOrWhiteSpace($defines)) {
            $arguments.Add("-D$defines")
        }
    }

    $arguments.Add($fullPas)

    $relativePas = Get-RelativePathCompat `
        -BasePath $projectDirectory `
        -TargetPath $fullPas

    Write-Host (
        "  🧩 DELPHI -> C++  {0}  [{1} | {2}]" -f `
        $relativePas,
        $compilerInfo.Executable,
        $Platform
    ) -ForegroundColor Magenta

    $oldLocation = Get-Location

    try {
        Set-Location -LiteralPath (Split-Path -Parent $fullPas)

        $outputLines = @(
            & $compilerCommand.Source @arguments 2>&1 |
                ForEach-Object { [string]$_ }
        )

        $exitCode = $LASTEXITCODE
    }
    finally {
        Set-Location -LiteralPath $oldLocation.Path
    }

    foreach ($line in $outputLines) {
        if (
            $line -match '(?i)\b(error|fatal)\b' -or
            $line -match '(?i)^[EF]\d{4}\b'
        ) {
            Write-Host $line -ForegroundColor Red
        }
        elseif (
            $line -match '(?i)\bwarning\b' -or
            $line -match '(?i)^W\d{4}\b'
        ) {
            Write-Host $line -ForegroundColor Yellow
        }
        elseif (-not [string]::IsNullOrWhiteSpace($line)) {
            Write-Host $line -ForegroundColor DarkGray
        }
    }

    if ($exitCode -ne 0) {
        Throw-RadError (
            "Delphi compiler falhou para '{0}' com ExitCode={1}." -f `
            $relativePas,
            $exitCode
        )
    }

    $hpp = Find-GeneratedDelphiHpp `
        -HppDirectory $outputs.HppDirectory `
        -PasPath $fullPas

    if ($null -eq $hpp) {
        Throw-RadError @"
O Delphi compiler terminou sem erro, mas não encontrei o HPP esperado.

Unit:
  $fullPas

Diretório HPP:
  $($outputs.HppDirectory)
"@
    }

    $object = Ensure-GeneratedDelphiObjectInTarget `
        -PasPath $fullPas `
        -TargetDirectory $outputs.TargetDirectory `
        -HppDirectory $outputs.HppDirectory `
        -ObjectExtensions @($compilerInfo.ObjectExtensions)

    if ($null -eq $object) {
        Throw-RadError @"
O Delphi compiler terminou sem erro, mas não encontrei o objeto C++ da Unit.

Unit:
  $fullPas

Target:
  $($outputs.TargetDirectory)
"@
    }

    Write-RadOk (
        "Delphi interoperável: HPP={0} | OBJ={1}" -f `
        $hpp,
        $object
    )

    return [PSCustomObject]@{
        PasPath = $fullPas
        HppPath = $hpp
        ObjectPath = $object
        TargetDirectory = $outputs.TargetDirectory
        HppDirectory = $outputs.HppDirectory
        Compiler = $compilerInfo.Executable
    }
}

function Add-GeneratedDelphiHppToProject {
    param(
        [Parameter(Mandatory = $true)][System.Xml.XmlDocument]$Document,
        [Parameter(Mandatory = $true)][string]$ProjectPath,
        [Parameter(Mandatory = $true)][string]$PasPath,
        [Parameter(Mandatory = $true)][string]$HppPath,
        [Parameter(Mandatory = $true)][ref]$Modified
    )

    $projectDirectory = Split-Path -Parent $ProjectPath

    Add-OrUpdateStandaloneHeader `
        -Document $Document `
        -ProjectPath $ProjectPath `
        -HeaderPath $HppPath `
        -Modified $Modified

    $pasNode = Find-DelphiProjectNodeForFile `
        -Document $Document `
        -ProjectDirectory $projectDirectory `
        -PasPath $PasPath

    if ($null -eq $pasNode) {
        return
    }

    $pasVirtualFolder = $pasNode.SelectSingleNode(
        "./*[local-name()='VirtualFolder']"
    )

    if (
        $null -eq $pasVirtualFolder -or
        [string]::IsNullOrWhiteSpace($pasVirtualFolder.InnerText)
    ) {
        return
    }

    $hppNode = Find-ProjectItemNodeForFile `
        -Document $Document `
        -ProjectDirectory $projectDirectory `
        -FilePath $HppPath `
        -ItemTypes @("None")

    if ($null -eq $hppNode) {
        return
    }

    if (
        Set-ProjectItemVirtualFolder `
            -Document $Document `
            -ProjectItemNode $hppNode `
            -VirtualFolderId $pasVirtualFolder.InnerText.Trim()
    ) {
        $Modified.Value = $true
        Write-RadInfo "HPP Delphi herdou a pasta virtual da Unit .pas."
    }
}

function Invoke-SpecificDelphiHppGeneration {
    param(
        [Parameter(Mandatory = $true)][System.Xml.XmlDocument]$Document,
        [Parameter(Mandatory = $true)][string]$ProjectPath,
        [Parameter(Mandatory = $true)][string]$Platform,
        [Parameter(Mandatory = $true)][string]$Config,
        [Parameter(Mandatory = $true)][string]$PasArgument,
        [Parameter(Mandatory = $true)][ref]$Modified
    )

    $projectDirectory = Split-Path -Parent $ProjectPath
    $pasPath = Resolve-PathFromProjectOrCurrent `
        -Value $PasArgument `
        -ProjectDirectory $projectDirectory

    if (-not (Test-Path -LiteralPath $pasPath -PathType Leaf)) {
        Throw-RadError "--generate-delphi-hpp: .pas não existe: $pasPath"
    }

    if ([System.IO.Path]::GetExtension($pasPath) -ine ".pas") {
        Throw-RadError "--generate-delphi-hpp aceita somente arquivo .pas: $pasPath"
    }

    $pasNode = Find-DelphiProjectNodeForFile `
        -Document $Document `
        -ProjectDirectory $projectDirectory `
        -PasPath $pasPath

    $pasIsRegistered = $null -ne $pasNode

    $result = Invoke-DelphiInteropCompile `
        -Document $Document `
        -ProjectPath $ProjectPath `
        -Platform $Platform `
        -Config $Config `
        -PasPath $pasPath

    if ($pasIsRegistered) {
        Add-GeneratedDelphiHppToProject `
            -Document $Document `
            -ProjectPath $ProjectPath `
            -PasPath $pasPath `
            -HppPath $result.HppPath `
            -Modified $Modified
    }
    else {
        Write-RadInfo ("Delphi .pas compilado fora do cbproj; HPP/OBJ gerados sem alterar o projeto: {0}" -f $pasPath)
    }

    return $result
}

function Invoke-AllRegisteredDelphiInteropUnits {
    param(
        [Parameter(Mandatory = $true)][System.Xml.XmlDocument]$Document,
        [Parameter(Mandatory = $true)][string]$ProjectPath,
        [Parameter(Mandatory = $true)][string]$Platform,
        [Parameter(Mandatory = $true)][string]$Config
    )

    $projectDirectory = Split-Path -Parent $ProjectPath
    $units = @(
        Get-RegisteredDelphiUnits `
            -Document $Document `
            -ProjectDirectory $projectDirectory
    )

    if ($units.Count -eq 0) {
        return
    }

    Write-RadInfo (
        "Pré-compilando {0} Unit(s) Delphi para interoperabilidade C++..." -f `
        $units.Count
    )

    foreach ($unit in $units) {
        [void](Invoke-DelphiInteropCompile `
            -Document $Document `
            -ProjectPath $ProjectPath `
            -Platform $Platform `
            -Config $Config `
            -PasPath $unit.PhysicalPath)
    }

    Write-RadOk "Pré-compilação Delphi concluída antes dos arquivos C++."
}


function Clear-ProjectItemVirtualFolder {
    param(
        [Parameter(Mandatory = $true)][System.Xml.XmlElement]$ProjectItemNode
    )

    $virtualFolderNode = $ProjectItemNode.SelectSingleNode(
        "./*[local-name()='VirtualFolder']"
    )

    if ($null -eq $virtualFolderNode) {
        return $false
    }

    $parent = $virtualFolderNode.ParentNode
    [void]$parent.RemoveChild($virtualFolderNode)
    return $true
}

function Get-CbprojVirtualFolderByReference {
    param(
        [Parameter(Mandatory = $true)][System.Xml.XmlDocument]$Document,
        [Parameter(Mandatory = $true)][string]$Reference
    )

    $trimmed = $Reference.Trim().Trim('"')

    if ([string]::IsNullOrWhiteSpace($trimmed)) {
        return $null
    }

    $looksLikeGuid = $trimmed -match '^\{?[0-9A-Fa-f]{8}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{12}\}?$'

    if ($looksLikeGuid) {
        $normalizedGuid = $trimmed.Trim('{}')

        foreach ($folder in @(Get-CbprojVirtualFolders -Document $Document)) {
            if ($folder.ID.Trim('{}') -ieq $normalizedGuid) {
                return $folder
            }
        }

        return $null
    }

    return Get-CbprojVirtualFolderByPath `
        -Document $Document `
        -VirtualFolderPath $trimmed
}

function Get-CbprojVirtualFolderNodeById {
    param(
        [Parameter(Mandatory = $true)][System.Xml.XmlDocument]$Document,
        [Parameter(Mandatory = $true)][string]$VirtualFolderId
    )

    $normalized = $VirtualFolderId.Trim('{}')

    foreach ($node in @(
        $Document.SelectNodes(
            "//*[local-name()='ProjectExtensions']//*[local-name()='VFOLDERS']//*[local-name()='VFOLDER'][@ID]"
        )
    )) {
        if ($node.GetAttribute('ID').Trim('{}') -ieq $normalized) {
            return $node
        }
    }

    return $null
}

function Set-ProjectItemVirtualDestination {
    param(
        [Parameter(Mandatory = $true)][System.Xml.XmlDocument]$Document,
        [Parameter(Mandatory = $true)][System.Xml.XmlElement]$ProjectItemNode,
        [AllowNull()][object]$DestinationFolder
    )

    if ($null -eq $DestinationFolder) {
        return Clear-ProjectItemVirtualFolder -ProjectItemNode $ProjectItemNode
    }

    return Set-ProjectItemVirtualFolder `
        -Document $Document `
        -ProjectItemNode $ProjectItemNode `
        -VirtualFolderId $DestinationFolder.ID
}

function Move-ProjectCodeItemVirtualFolder {
    param(
        [Parameter(Mandatory = $true)][System.Xml.XmlDocument]$Document,
        [Parameter(Mandatory = $true)][string]$ProjectPath,
        [Parameter(Mandatory = $true)][string]$CodeFileArgument,
        [AllowNull()][object]$DestinationFolder,
        [Parameter(Mandatory = $true)][ref]$Modified
    )

    $projectDirectory = Split-Path -Parent $ProjectPath
    $item = Resolve-ProjectCodeItem `
        -Document $Document `
        -ProjectDirectory $projectDirectory `
        -Argument $CodeFileArgument

    $changed = Set-ProjectItemVirtualDestination `
        -Document $Document `
        -ProjectItemNode $item.Node `
        -DestinationFolder $DestinationFolder

    # Se a Unit tiver um header também cadastrado explicitamente como <None>,
    # mantém os dois itens visualmente na mesma VFOLDER do RAD Studio.
    if (-not [string]::IsNullOrWhiteSpace($item.DependentOn)) {
        $headerPhysical = Resolve-ProjectItemPhysicalPath `
            -Include $item.DependentOn `
            -ProjectDirectory $projectDirectory

        if (-not [string]::IsNullOrWhiteSpace($headerPhysical)) {
            $headerNode = Find-ProjectItemNodeForFile `
                -Document $Document `
                -ProjectDirectory $projectDirectory `
                -FilePath $headerPhysical `
                -ItemTypes @('None')

            if ($null -ne $headerNode) {
                if (Set-ProjectItemVirtualDestination `
                    -Document $Document `
                    -ProjectItemNode $headerNode `
                    -DestinationFolder $DestinationFolder
                ) {
                    $changed = $true
                }
            }
        }
    }

    if ($changed) {
        $Modified.Value = $true
        $destinationText = if ($null -eq $DestinationFolder) {
            '<raiz do projeto>'
        }
        else {
            $DestinationFolder.Path
        }

        Write-RadOk "Item movido virtualmente: $($item.Include) -> $destinationText"
    }
    else {
        Write-RadInfo "Item já estava no destino virtual solicitado: $($item.Include)"
    }
}

function Move-CbprojVirtualFolder {
    param(
        [Parameter(Mandatory = $true)][System.Xml.XmlDocument]$Document,
        [Parameter(Mandatory = $true)][string]$SourceReference,
        [AllowNull()][object]$DestinationFolder,
        [Parameter(Mandatory = $true)][ref]$Modified
    )

    $source = Get-CbprojVirtualFolderByReference `
        -Document $Document `
        -Reference $SourceReference

    if ($null -eq $source) {
        Throw-RadError "Pasta virtual não encontrada no cbproj: $SourceReference"
    }

    if ($null -ne $DestinationFolder) {
        if ($DestinationFolder.ID.Trim('{}') -ieq $source.ID.Trim('{}')) {
            Throw-RadError "Uma pasta virtual não pode ser movida para dentro dela mesma: $($source.Path)"
        }

        if (
            $DestinationFolder.Path.Length -gt $source.Path.Length -and
            $DestinationFolder.Path.StartsWith(
                $source.Path + '\',
                [System.StringComparison]::OrdinalIgnoreCase
            )
        ) {
            Throw-RadError "Uma pasta virtual não pode ser movida para dentro de uma de suas subpastas: $($source.Path) -> $($DestinationFolder.Path)"
        }
    }

    $sourceNode = Get-CbprojVirtualFolderNodeById `
        -Document $Document `
        -VirtualFolderId $source.ID

    if ($null -eq $sourceNode) {
        Throw-RadError "Não foi possível localizar o nó XML da VFOLDER: $($source.Path) [$($source.ID)]"
    }

    $destinationParent = if ($null -eq $DestinationFolder) {
        $Document.SelectSingleNode(
            "//*[local-name()='ProjectExtensions']//*[local-name()='VFOLDERS']"
        )
    }
    else {
        Get-CbprojVirtualFolderNodeById `
            -Document $Document `
            -VirtualFolderId $DestinationFolder.ID
    }

    if ($null -eq $destinationParent) {
        Throw-RadError "Não foi possível localizar o destino da pasta virtual."
    }

    # Nada a fazer se ela já está diretamente no destino informado.
    if ($sourceNode.ParentNode -eq $destinationParent) {
        Write-RadInfo "Pasta virtual já está no destino solicitado: $($source.Path)"
        return
    }

    # Não mescla silenciosamente duas VFOLDERs homônimas.
    foreach ($child in $destinationParent.ChildNodes) {
        if (
            $child.NodeType -eq [System.Xml.XmlNodeType]::Element -and
            $child.LocalName -eq 'VFOLDER' -and
            $child -ne $sourceNode -and
            $child.GetAttribute('name').Trim() -ieq $source.Name
        ) {
            $destinationPath = if ($null -eq $DestinationFolder) {
                '<raiz do projeto>'
            }
            else {
                $DestinationFolder.Path
            }

            Throw-RadError "Já existe uma pasta virtual chamada '$($source.Name)' diretamente em $destinationPath."
        }
    }

    $oldPath = $source.Path
    $oldParent = $sourceNode.ParentNode
    [void]$oldParent.RemoveChild($sourceNode)

    # A indentação é apenas estética; o GUID e o nó VFOLDER são preservados.
    [void]$destinationParent.AppendChild($Document.CreateWhitespace("`r`n          "))
    [void]$destinationParent.AppendChild($sourceNode)
    [void]$destinationParent.AppendChild($Document.CreateWhitespace("`r`n        "))

    $Modified.Value = $true

    $newPath = if ($null -eq $DestinationFolder) {
        $source.Name
    }
    else {
        "$($DestinationFolder.Path)\$($source.Name)"
    }

    Write-RadOk "Pasta virtual movida: $oldPath -> $newPath"
    Write-RadInfo "A operação altera somente a organização virtual do cbproj; arquivos e diretórios físicos não são movidos."
}

function Get-CbprojVirtualFolderByPath {
    param(
        [Parameter(Mandatory = $true)][System.Xml.XmlDocument]$Document,
        [Parameter(Mandatory = $true)][string]$VirtualFolderPath
    )

    $normalized = $VirtualFolderPath.Replace("/", "\").Trim("\")

    if ([string]::IsNullOrWhiteSpace($normalized)) {
        return $null
    }

    return @(
        Get-CbprojVirtualFolders -Document $Document
    ) | Where-Object {
        $_.Path.Replace("/", "\").Trim("\") -ieq $normalized
    } | Select-Object -First 1
}

function Get-RequestedVirtualFolderForFile {
    param(
        [Parameter(Mandatory = $true)][System.Xml.XmlDocument]$Document,
        [Parameter(Mandatory = $true)][string]$ProjectDirectory,
        [Parameter(Mandatory = $true)][string]$FilePath,
        [AllowEmptyString()][string]$ExplicitVirtualFolderPath
    )

    if (-not [string]::IsNullOrWhiteSpace($ExplicitVirtualFolderPath)) {
        $folder = Get-CbprojVirtualFolderByPath `
            -Document $Document `
            -VirtualFolderPath $ExplicitVirtualFolderPath

        if ($null -eq $folder) {
            Throw-RadError "Pasta virtual não encontrada no cbproj: $ExplicitVirtualFolderPath"
        }

        return $folder
    }

    return Find-CbprojVirtualFolderForFile `
        -Document $Document `
        -ProjectDirectory $ProjectDirectory `
        -FilePath $FilePath
}

function Get-OrCreateCbprojVirtualFoldersRoot {
    param(
        [Parameter(Mandatory = $true)][System.Xml.XmlDocument]$Document,
        [Parameter(Mandatory = $true)][ref]$Modified
    )

    $root = $Document.SelectSingleNode(
        "//*[local-name()='ProjectExtensions']//*[local-name()='VFOLDERS']"
    )

    if ($null -ne $root) {
        return $root
    }

    $personality = $Document.SelectSingleNode(
        "//*[local-name()='ProjectExtensions']/*[local-name()='BorlandProject']/*[local-name()='CPlusPlusBuilder.Personality']"
    )

    if ($null -eq $personality) {
        Throw-RadError "Não foi possível localizar CPlusPlusBuilder.Personality para criar VFOLDERS no cbproj."
    }

    $root = New-ElementLikeProject -Document $Document -Name "VFOLDERS"
    [void]$personality.AppendChild($Document.CreateWhitespace("`r`n        "))
    [void]$personality.AppendChild($root)
    [void]$personality.AppendChild($Document.CreateWhitespace("`r`n      "))
    $Modified.Value = $true

    return $root
}

function Ensure-CbprojVirtualFolderPath {
    param(
        [Parameter(Mandatory = $true)][System.Xml.XmlDocument]$Document,
        [Parameter(Mandatory = $true)][string]$VirtualFolderPath,
        [Parameter(Mandatory = $true)][ref]$Modified
    )

    $normalized = $VirtualFolderPath.Replace("/", "\").Trim("\")

    if ([string]::IsNullOrWhiteSpace($normalized)) {
        Throw-RadError "Informe um nome/caminho válido para a pasta virtual."
    }

    $segments = @(
        $normalized.Split("\") |
            ForEach-Object { $_.Trim() } |
            Where-Object { -not [string]::IsNullOrWhiteSpace($_) }
    )

    if ($segments.Count -eq 0) {
        Throw-RadError "Informe um nome/caminho válido para a pasta virtual."
    }

    foreach ($segment in $segments) {
        if ($segment.IndexOfAny([System.IO.Path]::GetInvalidFileNameChars()) -ge 0) {
            Throw-RadError "Nome inválido de pasta virtual: $segment"
        }
    }

    $parent = Get-OrCreateCbprojVirtualFoldersRoot -Document $Document -Modified $Modified
    $currentPath = ""
    $currentNode = $null

    foreach ($segment in $segments) {
        $existing = $null

        foreach ($child in $parent.ChildNodes) {
            if (
                $child.NodeType -eq [System.Xml.XmlNodeType]::Element -and
                $child.LocalName -eq "VFOLDER" -and
                $child.GetAttribute("name").Trim() -ieq $segment
            ) {
                $existing = $child
                break
            }
        }

        if ($null -eq $existing) {
            $existing = New-ElementLikeProject -Document $Document -Name "VFOLDER"
            $existing.SetAttribute(
                "ID",
                ([guid]::NewGuid().ToString("B").ToUpperInvariant())
            )
            $existing.SetAttribute("name", $segment)

            [void]$parent.AppendChild($Document.CreateWhitespace("`r`n          "))
            [void]$parent.AppendChild($existing)
            [void]$parent.AppendChild($Document.CreateWhitespace("`r`n        "))
            $Modified.Value = $true
        }

        $currentPath = if ([string]::IsNullOrWhiteSpace($currentPath)) {
            $segment
        }
        else {
            "$currentPath\$segment"
        }

        $parent = $existing
        $currentNode = $existing
    }

    return [PSCustomObject]@{
        Path = $currentPath
        Name = $segments[-1]
        ID = $currentNode.GetAttribute("ID")
        Node = $currentNode
    }
}

function Ensure-NewVirtualFolderPhysicalDirectory {
    param(
        [Parameter(Mandatory = $true)][string]$ProjectPath,
        [Parameter(Mandatory = $true)][string]$VirtualFolderPath
    )

    $projectDirectory = Split-Path -Parent $ProjectPath
    $normalized = $VirtualFolderPath.Replace("/", "\").Trim("\")
    $segments = @($normalized.Split("\") | Where-Object { $_.Trim().Length -gt 0 })

    if ($segments.Count -eq 0) {
        return $null
    }

    $physical = Join-Path $projectDirectory $normalized

    if ($segments.Count -eq 1) {
        if (-not (Test-Path -LiteralPath $physical -PathType Container)) {
            New-Item -ItemType Directory -Path $physical -Force | Out-Null
            Write-RadOk "Pasta física criada: $physical"
        }
        return $physical
    }

    $parentVirtual = ($segments[0..($segments.Count - 2)] -join "\")
    $parentPhysical = Join-Path $projectDirectory $parentVirtual

    if (Test-Path -LiteralPath $parentPhysical -PathType Container) {
        if (-not (Test-Path -LiteralPath $physical -PathType Container)) {
            New-Item -ItemType Directory -Path $physical -Force | Out-Null
            Write-RadOk "Subpasta física criada: $physical"
        }
        return $physical
    }

    Write-RadWarn (
        "A pasta virtual pai não possui caminho físico correspondente; " +
        "a subpasta foi criada somente no cbproj: $normalized"
    )
    return $null
}

function Find-CaseInsensitivePhysicalChildDirectory {
    param(
        [Parameter(Mandatory = $true)][string]$ParentDirectory,
        [Parameter(Mandatory = $true)][string]$ChildName
    )

    if (-not (Test-Path -LiteralPath $ParentDirectory -PathType Container)) {
        return $null
    }

    foreach ($child in @(
        Get-ChildItem `
            -LiteralPath $ParentDirectory `
            -Directory `
            -Force `
            -ErrorAction SilentlyContinue
    )) {
        if ($child.Name -ieq $ChildName) {
            return [System.IO.Path]::GetFullPath($child.FullName)
        }
    }

    return $null
}

function Resolve-VirtualFolderPhysicalDirectoryForNewItem {
    param(
        [Parameter(Mandatory = $true)][string]$ProjectPath,
        [Parameter(Mandatory = $true)][string]$VirtualFolderPath
    )

    # Sempre usa como base o diretório do CBPROJ que receberá o item.
    # Isso continua correto quando o workspace vier de um .groupproj com
    # vários projetos em diretórios diferentes.
    $projectDirectory = [System.IO.Path]::GetFullPath(
        (Split-Path -Parent $ProjectPath)
    )

    $normalized = $VirtualFolderPath.Replace('/', '\').Trim('\')
    $segments = @(
        $normalized.Split('\') |
            ForEach-Object { $_.Trim() } |
            Where-Object { -not [string]::IsNullOrWhiteSpace($_) }
    )

    if ($segments.Count -eq 0) {
        return $projectDirectory
    }

    $currentDirectory = $projectDirectory
    $existingSegmentCount = 0

    # Localiza o maior prefixo físico existente da VFOLDER. A procura é
    # deliberadamente case-insensitive, pois Windows/RAD podem ter casing
    # diferente entre VFOLDER e diretório físico.
    foreach ($segment in $segments) {
        $match = Find-CaseInsensitivePhysicalChildDirectory `
            -ParentDirectory $currentDirectory `
            -ChildName $segment

        if ([string]::IsNullOrWhiteSpace($match)) {
            break
        }

        $currentDirectory = $match
        $existingSegmentCount++
    }

    # Regra de fallback: se nem o primeiro segmento virtual possui uma pasta
    # física equivalente, NÃO materializa a árvore virtual. O arquivo é criado
    # diretamente na raiz física deste CBPROJ e continua associado à VFOLDER.
    if ($existingSegmentCount -eq 0) {
        Write-RadWarn (
            "A pasta virtual '$VirtualFolderPath' não possui nenhum prefixo físico " +
            "correspondente. O arquivo será criado na raiz física do cbproj e " +
            "continuará associado à pasta virtual."
        )

        return $projectDirectory
    }

    # Já existe ao menos um prefixo físico. A partir da última pasta encontrada,
    # cria os segmentos restantes exatamente com o casing informado pelo usuário.
    # A procura acima foi case-insensitive; a criação abaixo é case-sensitive no
    # sentido de preservar a grafia solicitada no nome gravado no filesystem.
    if ($existingSegmentCount -lt $segments.Count) {
        for ($index = $existingSegmentCount; $index -lt $segments.Count; $index++) {
            $segment = $segments[$index]
            $newDirectory = Join-Path $currentDirectory $segment

            # Evita uma corrida entre a procura e a criação. Caso alguma pasta
            # equivalente tenha surgido, reutiliza-a case-insensitivamente.
            $existing = Find-CaseInsensitivePhysicalChildDirectory `
                -ParentDirectory $currentDirectory `
                -ChildName $segment

            if (-not [string]::IsNullOrWhiteSpace($existing)) {
                $currentDirectory = $existing
                continue
            }

            New-Item `
                -ItemType Directory `
                -Path $newDirectory `
                -ErrorAction Stop |
                Out-Null

            $currentDirectory = [System.IO.Path]::GetFullPath($newDirectory)
            Write-RadOk "Pasta física criada: $currentDirectory"
        }
    }

    return $currentDirectory
}

function Test-PathInsideOrEqual {
    param(
        [Parameter(Mandatory = $true)][string]$BasePath,
        [Parameter(Mandatory = $true)][string]$CandidatePath
    )

    $base = [System.IO.Path]::GetFullPath($BasePath).TrimEnd('\')
    $candidate = [System.IO.Path]::GetFullPath($CandidatePath).TrimEnd('\')

    if ($candidate -ieq $base) {
        return $true
    }

    $prefix = $base + '\'

    return $candidate.StartsWith(
        $prefix,
        [System.StringComparison]::OrdinalIgnoreCase
    )
}

function Resolve-NewItemDirectory {
    param(
        [Parameter(Mandatory = $true)][string]$ProjectPath,
        [AllowEmptyString()][string]$RequestedDirectory,
        [AllowEmptyString()][string]$VirtualFolderPath
    )

    $projectDirectory = [System.IO.Path]::GetFullPath(
        (Split-Path -Parent $ProjectPath)
    )
    $directory = $null

    if (-not [string]::IsNullOrWhiteSpace($RequestedDirectory)) {
        $directory = if ([System.IO.Path]::IsPathRooted($RequestedDirectory)) {
            [System.IO.Path]::GetFullPath($RequestedDirectory)
        }
        else {
            [System.IO.Path]::GetFullPath(
                (Join-Path $projectDirectory $RequestedDirectory)
            )
        }
    }
    elseif (-not [string]::IsNullOrWhiteSpace($VirtualFolderPath)) {
        $directory = Resolve-VirtualFolderPhysicalDirectoryForNewItem `
            -ProjectPath $ProjectPath `
            -VirtualFolderPath $VirtualFolderPath
    }

    if ([string]::IsNullOrWhiteSpace($directory)) {
        $directory = $projectDirectory
    }

    if (-not (Test-Path -LiteralPath $directory -PathType Container)) {
        Throw-RadError "Diretório físico para o novo item não existe: $directory"
    }

    # Não usa MakeRelativeUri aqui: BasePath == TargetPath pode ser interpretado
    # como URI de arquivo e produzir '..\\<nome>' em algumas combinações,
    # causando falso positivo exatamente quando o destino é a própria raiz.
    if (-not (
        Test-PathInsideOrEqual `
            -BasePath $projectDirectory `
            -CandidatePath $directory
    )) {
        Throw-RadError (
            "Novos itens devem ser criados dentro do diretório do cbproj: " +
            $projectDirectory
        )
    }

    return [System.IO.Path]::GetFullPath($directory)
}

function Assert-NewItemName {
    param(
        [Parameter(Mandatory = $true)][string]$Name,
        [Parameter(Mandatory = $true)][string]$Kind
    )

    $trimmed = $Name.Trim()

    if ([string]::IsNullOrWhiteSpace($trimmed)) {
        Throw-RadError "Nome do novo item não pode ser vazio."
    }

    if ($trimmed.IndexOfAny([System.IO.Path]::GetInvalidFileNameChars()) -ge 0) {
        Throw-RadError "Nome de arquivo inválido: $trimmed"
    }

    if ($trimmed.Contains("\") -or $trimmed.Contains("/")) {
        Throw-RadError "Informe somente o nome do arquivo/Unit, sem caminho: $trimmed"
    }

    if ($Kind -eq "CppUnit") {
        if ($trimmed -notmatch '^[A-Za-z_][A-Za-z0-9_]*$') {
            Throw-RadError "Nome de Unit C++ inválido. Use um identificador C++ válido, preservando maiúsculas/minúsculas: $trimmed"
        }
    }

    if ($Kind -eq "DelphiUnit") {
        if ($trimmed -notmatch '^[A-Za-z_][A-Za-z0-9_]*$') {
            Throw-RadError "Nome de Unit Delphi inválido: $trimmed"
        }
    }

    return $trimmed
}

function Write-NewSourceFile {
    param(
        [Parameter(Mandatory = $true)][string]$Path,
        [Parameter(Mandatory = $true)][AllowEmptyString()][string]$Content
    )

    if (Test-Path -LiteralPath $Path) {
        Throw-RadError "O arquivo já existe e não será sobrescrito: $Path"
    }

    [System.IO.File]::WriteAllText(
        $Path,
        $Content,
        [System.Text.UTF8Encoding]::new($false)
    )

    Write-RadOk "Arquivo criado: $Path"
}

function New-BuilderBridgeProjectItem {
    param(
        [Parameter(Mandatory = $true)][System.Xml.XmlDocument]$Document,
        [Parameter(Mandatory = $true)][string]$ProjectPath,
        [Parameter(Mandatory = $true)][string]$Kind,
        [Parameter(Mandatory = $true)][string]$Name,
        [AllowEmptyString()][string]$RequestedDirectory,
        [AllowEmptyString()][string]$VirtualFolderPath,
        [Parameter(Mandatory = $true)][ref]$Modified
    )

    $name = Assert-NewItemName -Name $Name -Kind $Kind
    $directory = Resolve-NewItemDirectory `
        -ProjectPath $ProjectPath `
        -RequestedDirectory $RequestedDirectory `
        -VirtualFolderPath $VirtualFolderPath

    if (-not [string]::IsNullOrWhiteSpace($VirtualFolderPath)) {
        $folder = Get-CbprojVirtualFolderByPath -Document $Document -VirtualFolderPath $VirtualFolderPath
        if ($null -eq $folder) {
            Throw-RadError "Pasta virtual não encontrada no cbproj: $VirtualFolderPath"
        }
    }

    $created = New-Object System.Collections.Generic.List[string]

    switch ($Kind) {
        "CppUnit" {
            $base = [System.IO.Path]::GetFileNameWithoutExtension($name)
            if ($name -ne $base) {
                Throw-RadError "Informe o nome da Unit C++ sem extensão: $name"
            }

            $headerPath = Join-Path $directory "$name.h"
            $cppPath = Join-Path $directory "$name.cpp"

            if (Test-Path -LiteralPath $headerPath) {
                Throw-RadError "O arquivo já existe e não será sobrescrito: $headerPath"
            }
            if (Test-Path -LiteralPath $cppPath) {
                Throw-RadError "O arquivo já existe e não será sobrescrito: $cppPath"
            }

            $headerContent = "//---------------------------------------------------------------------------`r`n`r`n#ifndef ${name}H`r`n#define ${name}H`r`n//---------------------------------------------------------------------------`r`n#endif`r`n"
            $cppContent = "//---------------------------------------------------------------------------`r`n`r`n#pragma hdrstop`r`n`r`n#include `"${name}.h`"`r`n//---------------------------------------------------------------------------`r`n#pragma package(smart_init)`r`n"

            Write-NewSourceFile -Path $headerPath -Content $headerContent
            Write-NewSourceFile -Path $cppPath -Content $cppContent

            Add-OrUpdateCppUnit `
                -Document $Document `
                -ProjectPath $ProjectPath `
                -CppPath $cppPath `
                -HeaderPath $headerPath `
                -ExplicitVirtualFolderPath $VirtualFolderPath `
                -Modified $Modified

            $created.Add($cppPath)
            $created.Add($headerPath)
        }

        "CppFile" {
            $givenExtension = [System.IO.Path]::GetExtension($name)
            if (-not [string]::IsNullOrWhiteSpace($givenExtension) -and $givenExtension -ine ".cpp") {
                Throw-RadError "--new-cpp-file aceita nome sem extensão ou terminado em .cpp: $name"
            }
            $fileName = if ($givenExtension -ieq ".cpp") { $name } else { "$name.cpp" }
            $filePath = Join-Path $directory $fileName
            Write-NewSourceFile -Path $filePath -Content ""
            Add-OrUpdateCppUnit `
                -Document $Document `
                -ProjectPath $ProjectPath `
                -CppPath $filePath `
                -ExplicitVirtualFolderPath $VirtualFolderPath `
                -Modified $Modified
            $created.Add($filePath)
        }

        "HeaderFile" {
            $extension = [System.IO.Path]::GetExtension($name)
            if ($extension -ine ".h" -and $extension -ine ".hpp") {
                Throw-RadError "--new-header-file exige nome terminado em .h ou .hpp: $name"
            }
            $filePath = Join-Path $directory $name
            Write-NewSourceFile -Path $filePath -Content ""
            Add-OrUpdateStandaloneHeader `
                -Document $Document `
                -ProjectPath $ProjectPath `
                -HeaderPath $filePath `
                -ExplicitVirtualFolderPath $VirtualFolderPath `
                -Modified $Modified
            $created.Add($filePath)
        }

        "DelphiUnit" {
            $base = [System.IO.Path]::GetFileNameWithoutExtension($name)
            if ($name -ne $base) {
                Throw-RadError "Informe o nome da Unit Delphi sem extensão: $name"
            }
            $pasPath = Join-Path $directory "$name.pas"
            $content = "unit $name;`r`n`r`ninterface`r`n`r`nimplementation`r`n`r`nend.`r`n"
            Write-NewSourceFile -Path $pasPath -Content $content
            Add-CodeFileToProject -Document $Document -ProjectPath $ProjectPath -CodeFileArgument $pasPath -ExplicitVirtualFolderPath $VirtualFolderPath -Modified $Modified
            $created.Add($pasPath)
        }

        default {
            Throw-RadError "Tipo de novo item não suportado: $Kind"
        }
    }

    return $created.ToArray()
}

function Add-CodeFileToProject {
    param(
        [Parameter(Mandatory = $true)][System.Xml.XmlDocument]$Document,
        [Parameter(Mandatory = $true)][string]$ProjectPath,
        [Parameter(Mandatory = $true)][string]$CodeFileArgument,
        [AllowEmptyString()][string]$ExplicitVirtualFolderPath,
        [Parameter(Mandatory = $true)][ref]$Modified
    )

    $projectDirectory = Split-Path -Parent $ProjectPath
    $filePath = Resolve-PathFromProjectOrCurrent `
        -Value $CodeFileArgument `
        -ProjectDirectory $projectDirectory

    if (-not (Test-Path -LiteralPath $filePath -PathType Leaf)) {
        Throw-RadError "Arquivo informado para cadastro não existe: $filePath"
    }

    $extension = [System.IO.Path]::GetExtension($filePath)

    if (
        $extension -ine ".cpp" -and
        $extension -ine ".h" -and
        $extension -ine ".hpp" -and
        $extension -ine ".pas"
    ) {
        Throw-RadError (
            "--add-code-file aceita somente .cpp, .h, .hpp ou .pas: {0}" -f `
            $filePath
        )
    }

    if ($extension -ieq ".pas") {
        # .pas criado pelo VS Code: registra como DelphiCompile.
        # A geração HPP/OBJ acontece no fluxo principal logo após salvar o cbproj.
        Add-OrUpdateDelphiPascalFile `
            -Document $Document `
            -ProjectPath $ProjectPath `
            -PasPath $filePath `
            -ExplicitVirtualFolderPath $ExplicitVirtualFolderPath `
            -Modified $Modified

        return
    }

    if ($extension -ieq ".cpp") {
        # Unit não visual: somente Nome.cpp + Nome.h, case-sensitive.
        # .hpp nunca é pareado automaticamente.
        $headerPath = Find-CaseSensitiveSiblingFile `
            -FilePath $filePath `
            -Extensions @(".h")

        $dfmPath = Find-CaseSensitiveSiblingFile `
            -FilePath $filePath `
            -Extensions @(".dfm")

        Add-OrUpdateCppUnit `
            -Document $Document `
            -ProjectPath $ProjectPath `
            -CppPath $filePath `
            -HeaderPath $headerPath `
            -DfmPath $dfmPath `
            -ExplicitVirtualFolderPath $ExplicitVirtualFolderPath `
            -Modified $Modified

        return
    }

    if ($extension -ieq ".h") {
        # Ao receber um .h, só vira Unit quando existe Nome.cpp com
        # o mesmo nome-base EXATAMENTE em maiúsculas/minúsculas.
        $cppPath = Find-CaseSensitiveSiblingFile `
            -FilePath $filePath `
            -Extensions @(".cpp")

        if ($null -ne $cppPath) {
            $dfmPath = Find-CaseSensitiveSiblingFile `
                -FilePath $cppPath `
                -Extensions @(".dfm")

            Add-OrUpdateCppUnit `
                -Document $Document `
                -ProjectPath $ProjectPath `
                -CppPath $cppPath `
                -HeaderPath $filePath `
                -DfmPath $dfmPath `
                -ExplicitVirtualFolderPath $ExplicitVirtualFolderPath `
                -Modified $Modified

            return
        }
    }

    # .h sem CPP correspondente e qualquer .hpp são headers individuais.
    Add-OrUpdateStandaloneHeader `
        -Document $Document `
        -ProjectPath $ProjectPath `
        -HeaderPath $filePath `
        -ExplicitVirtualFolderPath $ExplicitVirtualFolderPath `
        -Modified $Modified
}
function Get-ProjectItemVirtualFolderPath {
    param(
        [Parameter(Mandatory = $true)][System.Xml.XmlDocument]$Document,
        [Parameter(Mandatory = $true)][System.Xml.XmlElement]$Node
    )

    $vfNode = $Node.SelectSingleNode("./*[local-name()='VirtualFolder']")

    if ($null -eq $vfNode -or [string]::IsNullOrWhiteSpace($vfNode.InnerText)) {
        return $null
    }

    $vfId = $vfNode.InnerText.Trim()

    return (
        @(Get-CbprojVirtualFolders -Document $Document) |
            Where-Object { $_.ID -ieq $vfId } |
            Select-Object -ExpandProperty Path -First 1
    )
}

function Get-ProjectCodeItemCandidates {
    param(
        [Parameter(Mandatory = $true)][System.Xml.XmlDocument]$Document,
        [Parameter(Mandatory = $true)][string]$ProjectDirectory
    )

    foreach ($node in @(
        $Document.SelectNodes(
            "//*[local-name()='CppCompile' or local-name()='DelphiCompile' or local-name()='DCCReference' or local-name()='None'][@Include]"
        )
    )) {
        $include = $node.GetAttribute("Include")

        if ([string]::IsNullOrWhiteSpace($include)) {
            continue
        }

        $extension = [System.IO.Path]::GetExtension($include)

        if ($extension -notmatch '(?i)^\.(cpp|h|hpp|pas)$') {
            continue
        }

        $dependentNode = $node.SelectSingleNode("./*[local-name()='DependentOn']")
        $dependent = if ($null -ne $dependentNode) {
            $dependentNode.InnerText.Trim()
        }
        else {
            $null
        }

        $virtualPath = Get-ProjectItemVirtualFolderPath `
            -Document $Document `
            -Node $node

        $physical = Resolve-ProjectItemPhysicalPath `
            -Include $include `
            -ProjectDirectory $ProjectDirectory

        $dependentPhysical = $null

        if (-not [string]::IsNullOrWhiteSpace($dependent)) {
            $dependentPhysical = Resolve-ProjectItemPhysicalPath `
                -Include $dependent `
                -ProjectDirectory $ProjectDirectory
        }

        [PSCustomObject]@{
            Node = $node
            ItemType = $node.LocalName
            Include = $include
            PhysicalPath = $physical
            DependentOn = $dependent
            DependentPhysicalPath = $dependentPhysical
            VirtualFolderPath = $virtualPath
            FileName = [System.IO.Path]::GetFileName($include)
            BaseName = [System.IO.Path]::GetFileNameWithoutExtension($include)
            IsUnit = (
                -not [string]::IsNullOrWhiteSpace($dependent) -and
                [System.IO.Path]::GetExtension($dependent) -ieq ".h"
            )
        }
    }
}
function Resolve-ProjectCodeItem {
    param(
        [Parameter(Mandatory = $true)][System.Xml.XmlDocument]$Document,
        [Parameter(Mandatory = $true)][string]$ProjectDirectory,
        [Parameter(Mandatory = $true)][string]$Argument
    )

    $argumentTrimmed = $Argument.Trim().Trim('"')
    $argumentNormalized = $argumentTrimmed.Replace("/", "\").TrimStart([char[]]".\")
    $argumentLeaf = [System.IO.Path]::GetFileName($argumentNormalized)
    $argumentBase = [System.IO.Path]::GetFileNameWithoutExtension($argumentLeaf)
    $argumentExt = [System.IO.Path]::GetExtension($argumentLeaf)

    $physicalCandidate = $null

    try {
        $physicalCandidate = if ([System.IO.Path]::IsPathRooted($argumentTrimmed)) {
            [System.IO.Path]::GetFullPath($argumentTrimmed)
        }
        else {
            [System.IO.Path]::GetFullPath((Join-Path $ProjectDirectory $argumentTrimmed))
        }
    }
    catch {
        $physicalCandidate = $null
    }

    # IMPORTANTE: não use o nome $matches aqui.
    # $Matches é uma variável automática do PowerShell, atualizada por cada
    # operador -match/-notmatch. Como nomes de variáveis são case-insensitive,
    # uma lista chamada $matches seria sobrescrita por um Hashtable durante
    # esta própria rotina.
    $matchedItems = New-Object System.Collections.Generic.List[object]

    foreach ($item in @(Get-ProjectCodeItemCandidates -Document $Document -ProjectDirectory $ProjectDirectory)) {
        $isMatch = $false

        if (
            $null -ne $physicalCandidate -and
            (
                ($null -ne $item.PhysicalPath -and $item.PhysicalPath -ieq $physicalCandidate) -or
                ($null -ne $item.DependentPhysicalPath -and $item.DependentPhysicalPath -ieq $physicalCandidate)
            )
        ) {
            $isMatch = $true
        }

        $normalizedInclude = $item.Include.Replace("/", "\").TrimStart([char[]]".\")

        if (-not $isMatch -and $normalizedInclude -ieq $argumentNormalized) {
            $isMatch = $true
        }

        # Uma Unit também pode ser localizada pelo .h dependente.
        if (
            -not $isMatch -and
            -not [string]::IsNullOrWhiteSpace($item.DependentOn)
        ) {
            $normalizedDependent = $item.DependentOn.Replace("/", "\").TrimStart([char[]]".\")

            if ($normalizedDependent -ieq $argumentNormalized) {
                $isMatch = $true
            }
        }

        # Busca por pasta virtual + nome do CPP/header.
        if (
            -not $isMatch -and
            -not [string]::IsNullOrWhiteSpace($item.VirtualFolderPath)
        ) {
            $virtualCpp = (
                $item.VirtualFolderPath.Trim("\") + "\" + $item.FileName
            ).Trim("\")

            if ($virtualCpp -ieq $argumentNormalized) {
                $isMatch = $true
            }

            if (
                -not $isMatch -and
                -not [string]::IsNullOrWhiteSpace($item.DependentOn)
            ) {
                $virtualHeader = (
                    $item.VirtualFolderPath.Trim("\") + "\" +
                    [System.IO.Path]::GetFileName($item.DependentOn)
                ).Trim("\")

                if ($virtualHeader -ieq $argumentNormalized) {
                    $isMatch = $true
                }
            }
        }

        # Nome simples do arquivo ou nome-base da Unit.
        if (-not $isMatch -and $argumentNormalized -notmatch '\\') {
            if ($item.FileName -ieq $argumentLeaf) {
                $isMatch = $true
            }
            elseif (
                -not [string]::IsNullOrWhiteSpace($item.DependentOn) -and
                [System.IO.Path]::GetFileName($item.DependentOn) -ieq $argumentLeaf
            ) {
                $isMatch = $true
            }
            elseif (
                [string]::IsNullOrWhiteSpace($argumentExt) -and
                $item.BaseName -ieq $argumentBase
            ) {
                $isMatch = $true
            }
        }

        if ($isMatch) {
            $matchedItems.Add($item)
        }
    }

    if ($matchedItems.Count -eq 0) {
        Throw-RadError "Arquivo/Unit não encontrado no cbproj: $Argument"
    }

    $uniqueMatches = New-Object System.Collections.Generic.List[object]
    $seenNodes = @{}

    foreach ($match in $matchedItems) {
        $nodeKey = [System.Runtime.CompilerServices.RuntimeHelpers]::GetHashCode($match.Node)

        if (-not $seenNodes.ContainsKey($nodeKey)) {
            $seenNodes[$nodeKey] = $true
            $uniqueMatches.Add($match)
        }
    }

    if ($uniqueMatches.Count -gt 1) {
        $description = (
            $uniqueMatches |
                ForEach-Object {
                    $visual = if ([string]::IsNullOrWhiteSpace($_.VirtualFolderPath)) {
                        $_.Include
                    }
                    else {
                        "$($_.VirtualFolderPath)\$($_.FileName)"
                    }

                    "  - $visual [$($_.ItemType)]"
                }
        ) -join [Environment]::NewLine

        Throw-RadError @"
Mais de uma entrada corresponde a '$Argument'.
Informe o caminho relativo/físico ou o caminho da pasta virtual para desambiguar:
$description
"@
    }

    return $uniqueMatches[0]
}
function Remove-AssociatedFormResource {
    param(
        [Parameter(Mandatory = $true)][System.Xml.XmlDocument]$Document,
        [Parameter(Mandatory = $true)][string]$ProjectDirectory,
        [Parameter(Mandatory = $true)][string]$CppInclude
    )

    $cppFull = Resolve-ProjectItemPhysicalPath `
        -Include $CppInclude `
        -ProjectDirectory $ProjectDirectory

    if ($null -eq $cppFull) {
        return $false
    }

    $expectedDfm = [System.IO.Path]::ChangeExtension($cppFull, ".dfm")

    foreach ($node in @($Document.SelectNodes("//*[local-name()='FormResources'][@Include]"))) {
        $physical = Resolve-ProjectItemPhysicalPath `
            -Include $node.GetAttribute("Include") `
            -ProjectDirectory $ProjectDirectory

        if ($null -ne $physical -and $physical -ieq $expectedDfm) {
            Remove-ProjectItemNode -Node $node
            return $true
        }
    }

    return $false
}

function Remove-CodeFileFromProject {
    param(
        [Parameter(Mandatory = $true)][System.Xml.XmlDocument]$Document,
        [Parameter(Mandatory = $true)][string]$ProjectPath,
        [Parameter(Mandatory = $true)][string]$CodeFileArgument,
        [Parameter(Mandatory = $true)][ref]$Modified
    )

    $projectDirectory = Split-Path -Parent $ProjectPath

    $item = Resolve-ProjectCodeItem `
        -Document $Document `
        -ProjectDirectory $projectDirectory `
        -Argument $CodeFileArgument

    $include = $item.Include
    $dependent = $item.DependentOn

    if ($item.ItemType -eq "CppCompile" -or [System.IO.Path]::GetExtension($include) -ieq ".cpp") {
        [void](Remove-AssociatedFormResource `
            -Document $Document `
            -ProjectDirectory $projectDirectory `
            -CppInclude $include)
    }

    Remove-ProjectItemNode -Node $item.Node

    # Remove eventual header redundante cadastrado como <None> para a mesma Unit.
    if (-not [string]::IsNullOrWhiteSpace($dependent)) {
        $headerPhysical = Resolve-ProjectItemPhysicalPath `
            -Include $dependent `
            -ProjectDirectory $projectDirectory

        if ($null -ne $headerPhysical) {
            [void](Remove-StandaloneHeaderItemIfPresent `
                -Document $Document `
                -ProjectDirectory $projectDirectory `
                -HeaderPath $headerPhysical)
        }
    }

    $Modified.Value = $true

    if ($item.IsUnit) {
        Write-RadOk "Unit removida completamente do cbproj: $include + $dependent"
    }
    else {
        Write-RadOk "Arquivo removido completamente do cbproj: $include"
    }

    Write-RadInfo "Os arquivos físicos no disco NÃO foram apagados."
}

function Convert-BuildItemToNonBuildItem {
    param(
        [Parameter(Mandatory = $true)][System.Xml.XmlDocument]$Document,
        [Parameter(Mandatory = $true)][System.Xml.XmlElement]$CppNode
    )

    $parent = $CppNode.ParentNode
    $noneNode = New-ElementLikeProject -Document $Document -Name "None"

    foreach ($attribute in @($CppNode.Attributes)) {
        $noneNode.SetAttribute($attribute.Name, $attribute.Value)
    }

    foreach ($child in @($CppNode.ChildNodes)) {
        [void]$noneNode.AppendChild($child.CloneNode($true))
    }

    $marker = $noneNode.SelectSingleNode("./*[local-name()='RadToolsExcludedFromBuild']")

    if ($null -eq $marker) {
        [void]$noneNode.AppendChild(
            $Document.CreateWhitespace("`r`n            ")
        )

        $marker = New-ElementLikeProject `
            -Document $Document `
            -Name "RadToolsExcludedFromBuild"

        $marker.InnerText = "true"
        [void]$noneNode.AppendChild($marker)

        [void]$noneNode.AppendChild(
            $Document.CreateWhitespace("`r`n        ")
        )
    }

    [void]$parent.ReplaceChild($noneNode, $CppNode)

    return $noneNode
}

function Remove-CodeFileFromBuild {
    param(
        [Parameter(Mandatory = $true)][System.Xml.XmlDocument]$Document,
        [Parameter(Mandatory = $true)][string]$ProjectPath,
        [Parameter(Mandatory = $true)][string]$CodeFileArgument,
        [Parameter(Mandatory = $true)][ref]$Modified
    )

    $projectDirectory = Split-Path -Parent $ProjectPath

    $item = Resolve-ProjectCodeItem `
        -Document $Document `
        -ProjectDirectory $projectDirectory `
        -Argument $CodeFileArgument

    if ($item.ItemType -eq "None") {
        $extension = [System.IO.Path]::GetExtension($item.Include)

        if ($extension -ieq ".cpp") {
            Write-RadWarn ("CPP já está fora da compilação e continua no projeto: {0}" -f $item.Include)
        }
        elseif ($extension -ieq ".pas") {
            Write-RadWarn (
                "Delphi .pas já está fora da compilação e continua no projeto: {0}" -f `
                $item.Include
            )
        }
        else {
            Write-RadWarn (
                "Header não participa diretamente da compilação: {0}" -f `
                $item.Include
            )
        }

        return
    }

    [void](Convert-BuildItemToNonBuildItem `
        -Document $Document `
        -CppNode $item.Node)

    $Modified.Value = $true

    if ($item.IsUnit) {
        Write-RadOk (
            "Unit mantida no RAD Studio e removida da compilação: {0} + {1}" -f `
            $item.Include,
            $item.DependentOn
        )
    }
    else {
        Write-RadOk "CPP mantido no RAD Studio e removido da compilação: $($item.Include)"
    }
}

function Restore-CodeFileToBuildIfExcluded {
    param(
        [Parameter(Mandatory = $true)][System.Xml.XmlDocument]$Document,
        [Parameter(Mandatory = $true)][string]$ProjectDirectory,
        [Parameter(Mandatory = $true)][string]$CppPath
    )

    $noneNode = Find-ProjectItemNodeForFile `
        -Document $Document `
        -ProjectDirectory $ProjectDirectory `
        -FilePath $CppPath `
        -ItemTypes @("None")

    if ($null -eq $noneNode) {
        return $null
    }

    $marker = $noneNode.SelectSingleNode("./*[local-name()='RadToolsExcludedFromBuild']")

    if (
        $null -eq $marker -or
        $marker.InnerText.Trim() -ine "true"
    ) {
        return $null
    }

    $parent = $noneNode.ParentNode
    $cppNode = New-ElementLikeProject -Document $Document -Name "CppCompile"

    foreach ($attribute in @($noneNode.Attributes)) {
        $cppNode.SetAttribute($attribute.Name, $attribute.Value)
    }

    foreach ($child in @($noneNode.ChildNodes)) {
        if (
            $child.NodeType -eq [System.Xml.XmlNodeType]::Element -and
            $child.LocalName -eq "RadToolsExcludedFromBuild"
        ) {
            continue
        }

        [void]$cppNode.AppendChild($child.CloneNode($true))
    }

    if ($null -eq $cppNode.SelectSingleNode("./*[local-name()='BuildOrder']")) {
        [void]$cppNode.AppendChild(
            $Document.CreateWhitespace("`r`n            ")
        )

        $buildOrder = New-ElementLikeProject `
            -Document $Document `
            -Name "BuildOrder"

        $buildOrder.InnerText = [string](
            (Get-MaxBuildOrder -Document $Document) + 1
        )

        [void]$cppNode.AppendChild($buildOrder)
        [void]$cppNode.AppendChild(
            $Document.CreateWhitespace("`r`n        ")
        )
    }

    [void]$parent.ReplaceChild($cppNode, $noneNode)

    return $cppNode
}

function Save-ProjectXmlWithBackup {
    param(
        [Parameter(Mandatory = $true)][System.Xml.XmlDocument]$Document,
        [Parameter(Mandatory = $true)][string]$ProjectPath
    )

    $timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
    $backup = "$ProjectPath.rad-tools-$timestamp.bak"

    Copy-Item -LiteralPath $ProjectPath -Destination $backup -Force
    $Document.Save($ProjectPath)

    Write-RadOk "cbproj salvo. Backup: $backup"
}

function Get-SourceDirectorySet {
    param(
        [Parameter(Mandatory = $true)][System.Xml.XmlDocument]$Document,
        [Parameter(Mandatory = $true)][string]$ProjectDirectory
    )

    $set = @{}
    $set[[System.IO.Path]::GetFullPath($ProjectDirectory).ToLowerInvariant()] = $true

    foreach ($node in @($Document.SelectNodes("//*[@Include]"))) {
        $include = $node.GetAttribute("Include")

        if ($include -match '\$\(') {
            continue
        }

        $extension = [System.IO.Path]::GetExtension($include).ToLowerInvariant()

        if ($extension -notin @(".cpp", ".h", ".hpp", ".dfm")) {
            continue
        }

        try {
            $full = if ([System.IO.Path]::IsPathRooted($include)) {
                [System.IO.Path]::GetFullPath($include)
            }
            else {
                [System.IO.Path]::GetFullPath((Join-Path $ProjectDirectory $include))
            }

            $directory = Split-Path -Parent $full
            $set[$directory.ToLowerInvariant()] = $true
        }
        catch {
            # Ignora Include não resolvivel.
        }
    }

    return $set
}

function Show-ProjectDependencies {
    param(
        [Parameter(Mandatory = $true)][System.Xml.XmlDocument]$Document,
        [Parameter(Mandatory = $true)][string]$ProjectPath
    )

    $projectDirectory = Split-Path -Parent $ProjectPath
    $groups = [System.Collections.Generic.Dictionary[string, object]]::new([System.StringComparer]::Ordinal)

    function Add-DependencyFile {
        param([string]$PhysicalPath)

        if ([string]::IsNullOrWhiteSpace($PhysicalPath)) {
            return
        }

        $full = [System.IO.Path]::GetFullPath($PhysicalPath)
        $ext = [System.IO.Path]::GetExtension($full).ToLowerInvariant()

        if ($ext -notin @(".cpp", ".h", ".hpp", ".dfm")) {
            return
        }

        $base = [System.IO.Path]::Combine(
            [System.IO.Path]::GetDirectoryName($full),
            [System.IO.Path]::GetFileNameWithoutExtension($full)
        )

        $key = $base

        if (-not $groups.ContainsKey($key)) {
            $groups[$key] = [PSCustomObject]@{
                Base = $base
                Cpp = $null
                Header = $null
                Dfm = $null
            }
        }

        if ($ext -eq ".cpp") {
            $groups[$key].Cpp = $full
        }
        elseif ($ext -eq ".h" -or $ext -eq ".hpp") {
            if ($null -eq $groups[$key].Header -or $ext -eq ".h") {
                $groups[$key].Header = $full
            }
        }
        elseif ($ext -eq ".dfm") {
            $groups[$key].Dfm = $full
        }
    }

    foreach ($node in @($Document.SelectNodes("//*[@Include]"))) {
        $include = $node.GetAttribute("Include")

        if ($include -match '\$\(') {
            continue
        }

        $extension = [System.IO.Path]::GetExtension($include).ToLowerInvariant()

        if ($extension -notin @(".cpp", ".h", ".hpp", ".dfm")) {
            continue
        }

        try {
            $physical = if ([System.IO.Path]::IsPathRooted($include)) {
                [System.IO.Path]::GetFullPath($include)
            }
            else {
                [System.IO.Path]::GetFullPath((Join-Path $projectDirectory $include))
            }

            Add-DependencyFile -PhysicalPath $physical

            if ($extension -eq ".cpp") {
                $pairedH = Find-CaseSensitiveSiblingFile `
                    -FilePath $physical `
                    -Extensions @(".h")

                if ($null -ne $pairedH) {
                    Add-DependencyFile -PhysicalPath $pairedH
                }

                $pairedHpp = Find-CaseSensitiveSiblingFile `
                    -FilePath $physical `
                    -Extensions @(".hpp")

                if ($null -ne $pairedHpp) {
                    Add-DependencyFile -PhysicalPath $pairedHpp
                }

                $pairedDfm = Find-CaseSensitiveSiblingFile `
                    -FilePath $physical `
                    -Extensions @(".dfm")

                if ($null -ne $pairedDfm) {
                    Add-DependencyFile -PhysicalPath $pairedDfm
                }
            }
        }
        catch {
            # Ignora Includes não resolviveis.
        }
    }

    $sourceDirectories = Get-SourceDirectorySet -Document $Document -ProjectDirectory $projectDirectory

    foreach ($sourceDirectoryKey in $sourceDirectories.Keys) {
        if (-not (Test-Path -LiteralPath $sourceDirectoryKey -PathType Container)) {
            continue
        }

        foreach ($header in @(
            Get-ChildItem -LiteralPath $sourceDirectoryKey -File -ErrorAction SilentlyContinue |
                Where-Object { $_.Extension -ieq ".h" -or $_.Extension -ieq ".hpp" }
        )) {
            Add-DependencyFile -PhysicalPath $header.FullName
        }
    }

    $rows = New-Object System.Collections.Generic.List[object]

    foreach ($group in $groups.Values) {
        $type = $null

        if (
            $null -ne $group.Cpp -and
            $null -ne $group.Header -and
            [System.IO.Path]::GetExtension($group.Header) -ieq ".h" -and
            $null -ne $group.Dfm
        ) {
            $type = "Visual Unit"
        }
        elseif (
            $null -ne $group.Cpp -and
            $null -ne $group.Header -and
            [System.IO.Path]::GetExtension($group.Header) -ieq ".h"
        ) {
            $type = "Unit"
        }
        elseif ($null -ne $group.Cpp -and $null -ne $group.Header) {
            $type = "Pair (não-Unit)"
        }
        elseif ($null -eq $group.Cpp -and $null -ne $group.Header) {
            $type = "Single Header File"
        }
        elseif ($null -ne $group.Cpp) {
            $type = "Single C++ file"
        }
        else {
            continue
        }

        $paths = New-Object System.Collections.Generic.List[string]

        foreach ($physical in @($group.Cpp, $group.Header, $group.Dfm)) {
            if ($null -ne $physical -and (Test-Path -LiteralPath $physical -PathType Leaf)) {
                $paths.Add((Get-RelativePathCompat -BasePath $projectDirectory -TargetPath $physical))
            }
        }

        $rows.Add([PSCustomObject]@{
            Tipo = $type
            Caminho = ($paths -join " + ")
        })
    }

    Write-Host ""
    Write-Host "Dependências do cbproj" -ForegroundColor White
    Write-Host "----------------------" -ForegroundColor White

    if ($rows.Count -eq 0) {
        Write-RadWarn "Nenhuma dependência C++ classificável encontrada."
        return
    }

    $rows |
        Sort-Object Tipo, Caminho |
        Format-Table -Property Tipo, Caminho -AutoSize |
        Out-Host
}
function Find-OutputDirectory {
    param(
        [Parameter(Mandatory = $true)][string]$ProjectDirectory,
        [Parameter(Mandatory = $true)][string]$Platform,
        [Parameter(Mandatory = $true)][string]$Config
    )

    $candidates = @(
        (Join-Path (Join-Path $ProjectDirectory $Platform) $Config),
        (Join-Path $ProjectDirectory $Config),
        (Join-Path $ProjectDirectory ("{0}_{1}" -f $Platform, $Config)),
        (Join-Path $ProjectDirectory ("{0}_Build" -f $Config))
    )

    foreach ($candidate in $candidates) {
        if (Test-Path -LiteralPath $candidate -PathType Container) {
            return (Resolve-Path -LiteralPath $candidate).Path
        }
    }

    $matching = @(
        Get-ChildItem -LiteralPath $ProjectDirectory -Directory -Recurse -ErrorAction SilentlyContinue |
            Where-Object {
                $_.Name -ieq $Config -and
                -not (Test-IsIgnoredDirectory -BasePath $ProjectDirectory -Path $_.FullName)
            } |
            Sort-Object {
                if ($_.FullName -match "(?i)(^|\\)$([regex]::Escape($Platform))(\\|$)") { 0 } else { 1 }
            }, {
                $_.FullName.Length
            }
    )

    if ($matching.Count -gt 0) {
        return $matching[0].FullName
    }

    return $null
}

function Get-ExpectedExecutableNames {
    param(
        [Parameter(Mandatory = $true)][System.Xml.XmlDocument]$Document,
        [Parameter(Mandatory = $true)][string]$ProjectPath
    )

    $result = New-Object System.Collections.Generic.List[string]
    $result.Add(([System.IO.Path]::GetFileNameWithoutExtension($ProjectPath) + ".exe"))

    foreach ($nodeName in @("OutputName", "SanitizedProjectName")) {
        foreach ($node in @($Document.SelectNodes("//*[local-name()='$nodeName']"))) {
            $value = $node.InnerText.Trim()

            if ([string]::IsNullOrWhiteSpace($value) -or $value -match '\$\(') {
                continue
            }

            $name = [System.IO.Path]::GetFileName($value)

            if ([string]::IsNullOrWhiteSpace([System.IO.Path]::GetExtension($name))) {
                $name += ".exe"
            }

            if ([System.IO.Path]::GetExtension($name) -ieq ".exe" -and -not ($result -icontains $name)) {
                $result.Add($name)
            }
        }
    }

    return $result.ToArray()
}

function Remove-ProjectArtifacts {
    param(
        [Parameter(Mandatory = $true)][string]$OutputDirectory,
        [Parameter(Mandatory = $true)][System.Xml.XmlDocument]$Document,
        [Parameter(Mandatory = $true)][string]$ProjectPath,
        [Parameter(Mandatory = $true)][bool]$IncludeObjects
    )

    if (-not (Test-Path -LiteralPath $OutputDirectory -PathType Container)) {
        Write-RadInfo "Pasta de saída não existe. Nada para limpar: $OutputDirectory"
        return
    }

    Write-RadInfo "Limpando permanentemente com Remove-Item: $OutputDirectory"

    $extensions = @(
        ".pch",
        ".res",
        ".tds",
        ".map",
        ".ils",
        ".ilf",
        ".ild",
        ".ilc"
    )

    if ($IncludeObjects) {
        $extensions += ".obj"
    }

    $files = @(
        Get-ChildItem -LiteralPath $OutputDirectory -File -Recurse -ErrorAction SilentlyContinue |
            Where-Object {
                $extensions -contains $_.Extension.ToLowerInvariant()
            }
    )

    foreach ($file in $files) {
        Remove-Item -LiteralPath $file.FullName -Force
        Write-Host ("  DEL {0}" -f $file.FullName) -ForegroundColor DarkGray
    }

    $expectedNames = @(Get-ExpectedExecutableNames -Document $Document -ProjectPath $ProjectPath)

    $executables = @(
        Get-ChildItem -LiteralPath $OutputDirectory -Filter "*.exe" -File -Recurse -ErrorAction SilentlyContinue |
            Sort-Object LastWriteTime -Descending
    )

    $selectedExe = $executables |
        Where-Object { $expectedNames -icontains $_.Name } |
        Select-Object -First 1

    if ($null -eq $selectedExe -and $executables.Count -eq 1) {
        $selectedExe = $executables[0]
    }

    if ($null -ne $selectedExe) {
        Remove-Item -LiteralPath $selectedExe.FullName -Force
        Write-Host ("  DEL {0}" -f $selectedExe.FullName) -ForegroundColor DarkGray
    }

    $label = if ($IncludeObjects) { "artefatos + OBJ" } else { "artefatos" }
    Write-RadOk "Limpeza concluida: $label."
}

function Test-WarningLine {
    param(
        [Parameter(Mandatory = $true)]
        [AllowEmptyString()]
        [string]$Line
    )

    return (
        $Line -match '(?i)\bwarning\b' -or
        $Line -match '(?i)\[bcc\d*[^\]]*warning\]' -or
        $Line -match '(?i)\bW\d{3,5}\b'
    )
}

function Test-ErrorLine {
    param(
        [Parameter(Mandatory = $true)]
        [AllowEmptyString()]
        [string]$Line
    )

    return (
        $Line -match '(?i)\berror\b' -or
        $Line -match '(?i)\bfatal\b' -or
        $Line -match '(?i)\[bcc\d*[^\]]*error\]'
    )
}

function Get-CompilingCppFromLine {
    param(
        [Parameter(Mandatory = $true)]
        [AllowEmptyString()]
        [string]$Line
    )

    $matches = [regex]::Matches($Line, '(?i)(?:"([^"]+\.cpp)"|([A-Za-z]:\\[^\s"]+\.cpp)|([^\s"]+\.cpp))')

    if ($matches.Count -eq 0) {
        return $null
    }

    $last = $matches[$matches.Count - 1]

    foreach ($groupIndex in @(1, 2, 3)) {
        if ($last.Groups[$groupIndex].Success) {
            return $last.Groups[$groupIndex].Value
        }
    }

    return $null
}


function Get-LinkerFromLine {
    param(
        [Parameter(Mandatory = $true)]
        [AllowEmptyString()]
        [string]$Line
    )

    if ([string]::IsNullOrWhiteSpace($Line)) {
        return $null
    }

    $directMatch = [regex]::Match(
        $Line,
        '(?i)(?<![A-Za-z0-9_.-])(?<linker>ilink32|ilink64x|ilink64|lld-link|ld\.lld)(?:\.exe)?(?=$|[\s"''=:])'
    )

    if ($directMatch.Success) {
        return $directMatch.Groups["linker"].Value.ToLowerInvariant()
    }

    $linkExeMatch = [regex]::Match(
        $Line,
        '(?i)(?:^|[\s"''])((?:[A-Za-z]:\\[^"'']*\\)?link\.exe)(?=$|[\s"''])'
    )

    if ($linkExeMatch.Success) {
        return "link.exe"
    }

    $looksLikeLinkCommand = (
        $Line -notmatch '(?i)(?:^|\s)-c(?:\s|$)' -and
        (
            $Line -match '(?i)(?:^|\s)-o\s+\S+' -or
            $Line -match '(?i)/OUT:' -or
            $Line -match '(?i)\.(?:exe|dll|so|dylib)\b' -or
            $Line -match '(?i)(?:^|\s)-shared(?:\s|$)'
        )
    )

    if (-not $looksLikeLinkCommand) {
        return $null
    }

    $driverMatch = [regex]::Match(
        $Line,
        '(?i)(?<![A-Za-z0-9_.+-])(?<linker>(?:[A-Za-z0-9_.+-]*clang\+\+|clang\+\+|gcc|g\+\+|bcc64x|bcc64|bcc32c|bcc32))(?:\.exe)?(?=$|[\s"''])'
    )

    if ($driverMatch.Success) {
        return $driverMatch.Groups["linker"].Value.ToLowerInvariant()
    }

    return $null
}

function Initialize-WarningLog {
    param([Parameter(Mandatory = $true)][string]$ProjectDirectory)

    $vscodeDirectory = Join-Path $ProjectDirectory ".vscode"

    if (-not (Test-Path -LiteralPath $vscodeDirectory -PathType Container)) {
        New-Item -Path $vscodeDirectory -ItemType Directory -Force | Out-Null
    }

    $script:WarningLogPath = Join-Path $vscodeDirectory "rad-tools-warnings.log"

    Set-Content `
        -LiteralPath $script:WarningLogPath `
        -Value ("RAD Tools warnings - {0:yyyy-MM-dd HH:mm:ss}" -f (Get-Date)) `
        -Encoding UTF8
}

function Format-ElapsedTime {
    param(
        [Parameter(Mandatory = $true)]
        [TimeSpan]$Elapsed
    )

    if ($Elapsed.TotalDays -ge 1) {
        return "{0}:{1:00}:{2:00}:{3:00}.{4:000}" -f `
            [math]::Floor($Elapsed.TotalDays),
            $Elapsed.Hours,
            $Elapsed.Minutes,
            $Elapsed.Seconds,
            $Elapsed.Milliseconds
    }

    return "{0:00}:{1:00}:{2:00}.{3:000}" -f `
        $Elapsed.Hours,
        $Elapsed.Minutes,
        $Elapsed.Seconds,
        $Elapsed.Milliseconds
}

function Invoke-MSBuildFiltered {
    param(
        [Parameter(Mandatory = $true)][string]$ProjectPath,
        [Parameter(Mandatory = $true)][string[]]$MSBuildArguments,
        [Parameter(Mandatory = $true)][bool]$VerboseOutput
    )

    $msbuild = Get-Command "msbuild.exe" -ErrorAction SilentlyContinue

    if ($null -eq $msbuild) {
        Throw-RadError "MSBuild.exe não encontrado no ambiente atual."
    }

    $projectDirectory = Split-Path -Parent $ProjectPath
    Initialize-WarningLog -ProjectDirectory $projectDirectory

    $warningCount = 0
    $shownCpp = @{}
    $shownLinkers = @{}

    Push-Location $projectDirectory

    try {
        & $msbuild.Source @MSBuildArguments 2>&1 | ForEach-Object {
            $line = [string]$_

            if (Test-WarningLine -Line $line) {
                $warningCount++

                Add-Content `
                    -LiteralPath $script:WarningLogPath `
                    -Value $line `
                    -Encoding UTF8

                if ($VerboseOutput) {
                    Write-Host $line -ForegroundColor Yellow
                }

                return
            }

            $linker = Get-LinkerFromLine -Line $line

            if (-not [string]::IsNullOrWhiteSpace($linker)) {
                $linkerKey = $linker.ToLowerInvariant()

                if (-not $shownLinkers.ContainsKey($linkerKey)) {
                    $shownLinkers[$linkerKey] = $true
                    Write-Host ("  ⏳ LINKANDO com  {0}" -f $linker) -ForegroundColor Cyan
                }
            }

            if ($VerboseOutput) {
                if (Test-ErrorLine -Line $line) {
                    Write-Host $line -ForegroundColor Red
                }
                else {
                    Write-Host $line
                }

                return
            }

            if (Test-ErrorLine -Line $line) {
                Write-Host $line -ForegroundColor Red
                return
            }

            $cpp = Get-CompilingCppFromLine -Line $line

            if ($null -ne $cpp) {
                $key = $cpp.ToLowerInvariant()

                if (-not $shownCpp.ContainsKey($key)) {
                    $shownCpp[$key] = $true
                    Write-Host (" 🏗️ 🛠️ COMPILANDO  {0}" -f $cpp) -ForegroundColor White
                }

                return
            }

            if (
                $line -match '(?i)Build succeeded' -or
                $line -match '(?i)Build FAILED' -or
                $line -match '(?i)compilacao.*sucesso' -or
                $line -match '(?i)Time Elapsed'
            ) {
                Write-Host $line
            }
        }

        $exitCode = $LASTEXITCODE
    }
    finally {
        Pop-Location
    }

    if ($warningCount -gt 0) {
        Write-RadWarn "$warningCount warning(s) gravado(s) em: $script:WarningLogPath"

        if (-not $VerboseOutput) {
            Write-RadInfo "Use --verbose para vê-los também neste terminal."
        }
    }
    else {
        Write-RadOk "Nenhum warning capturado."
    }

    if ($exitCode -ne 0) {
        Throw-RadError "MSBuild falhou com ExitCode=$exitCode."
    }
}

function Get-MSBuildBaseArguments {
    param(
        [Parameter(Mandatory = $true)][System.Xml.XmlDocument]$Document,
        [Parameter(Mandatory = $true)][string]$ProjectPath,
        [Parameter(Mandatory = $true)][string]$Platform,
        [Parameter(Mandatory = $true)][string]$Config
    )

    $arguments = New-Object System.Collections.Generic.List[string]
    $arguments.Add($ProjectPath)
    $arguments.Add("/p:Config=$Config")
    $arguments.Add("/p:Platform=$Platform")
    $arguments.Add("/nologo")
    $arguments.Add("/v:normal")

    if ($Platform -ieq "Win32") {
        $selection = Get-Win32CompilerSelection `
            -Document $Document `
            -Platform $Platform `
            -Config $Config

        # Só passa a property quando o próprio cbproj a define.
        # Projeto antigo sem BCC_UseClassicCompiler fica 100% sob os targets
        # da versão do RAD Studio que o usuário selecionou.
        if ($selection.IsExplicit) {
            $arguments.Add(
                "/p:BCC_UseClassicCompiler=$($selection.Value)"
            )
        }
    }

    return ,$arguments
}

function Invoke-ProjectBuildAction {
    param(
        [Parameter(Mandatory = $true)][System.Xml.XmlDocument]$Document,
        [Parameter(Mandatory = $true)][string]$ProjectPath,
        [Parameter(Mandatory = $true)][string]$Platform,
        [Parameter(Mandatory = $true)][string]$Config,
        [Parameter(Mandatory = $true)][ValidateSet("Make", "Build")][string]$Target,
        [Parameter(Mandatory = $true)][bool]$VerboseOutput
    )

    $arguments = Get-MSBuildBaseArguments `
        -Document $Document `
        -ProjectPath $ProjectPath `
        -Platform $Platform `
        -Config $Config

    $arguments.Insert(1, "/t:$Target")

    if ($Platform -ieq "Win32") {
        $selection = Get-Win32CompilerSelection `
            -Document $Document `
            -Platform $Platform `
            -Config $Config

        $compilerLabel = switch ($selection.Mode) {
            "Classic"     { "BCC32 clássico" }
            "ClangWin32"  { "BCC32C" }
            default       { "padrão do RAD/cbproj" }
        }

        Write-RadInfo "MSBuild target: $Target | Config=$Config | Platform=$Platform | Compiler=$compilerLabel"
    }
    else {
        Write-RadInfo "MSBuild target: $Target | Config=$Config | Platform=$Platform"
    }

    Invoke-MSBuildFiltered `
        -ProjectPath $ProjectPath `
        -MSBuildArguments @($arguments) `
        -VerboseOutput $VerboseOutput
}

function Invoke-CodeFileBuild {
    param(
        [Parameter(Mandatory = $true)][System.Xml.XmlDocument]$Document,
        [Parameter(Mandatory = $true)][string]$ProjectPath,
        [Parameter(Mandatory = $true)][string]$Platform,
        [Parameter(Mandatory = $true)][string]$Config,
        [Parameter(Mandatory = $true)][string]$CodeFileArgument,
        [Parameter(Mandatory = $true)][bool]$VerboseOutput
    )

    $projectDirectory = Split-Path -Parent $ProjectPath
    $cppPath = Resolve-PathFromProjectOrCurrent -Value $CodeFileArgument -ProjectDirectory $projectDirectory

    if (-not (Test-Path -LiteralPath $cppPath -PathType Leaf)) {
        Throw-RadError "--code-file nao existe: $cppPath"
    }

    if ([System.IO.Path]::GetExtension($cppPath) -ine ".cpp") {
        Throw-RadError "--code-file aceita somente arquivo .cpp: $cppPath"
    }

    $cppNode = Find-CppNodeForFile `
        -Document $Document `
        -ProjectDirectory $projectDirectory `
        -CppPath $cppPath

    if ($null -eq $cppNode) {
        $relative = Get-RelativePathCompat -BasePath $projectDirectory -TargetPath $cppPath

        Throw-RadError @"
O arquivo '$relative' não está cadastrado no cbproj.
Cadastre explicitamente antes:
  .\$script:ToolName --add-code-file "$cppPath" --project "$ProjectPath"
"@
    }

    $include = $cppNode.GetAttribute("Include")

    $arguments = Get-MSBuildBaseArguments `
        -Document $Document `
        -ProjectPath $ProjectPath `
        -Platform $Platform `
        -Config $Config

    $arguments.Insert(1, "/t:MakeOne")
    $arguments.Add("/p:FileToCompile=$include")

    Write-RadInfo "Compilando uma unidade via MakeOne: $include"

    Invoke-MSBuildFiltered `
        -ProjectPath $ProjectPath `
        -MSBuildArguments @($arguments) `
        -VerboseOutput $VerboseOutput
}

function Find-GeneratedExecutable {
    param(
        [Parameter(Mandatory = $true)][string]$OutputDirectory,
        [Parameter(Mandatory = $true)][System.Xml.XmlDocument]$Document,
        [Parameter(Mandatory = $true)][string]$ProjectPath
    )

    if (-not (Test-Path -LiteralPath $OutputDirectory -PathType Container)) {
        return $null
    }

    $expected = @(Get-ExpectedExecutableNames -Document $Document -ProjectPath $ProjectPath)
    $all = @(
        Get-ChildItem -LiteralPath $OutputDirectory -Filter "*.exe" -File -Recurse -ErrorAction SilentlyContinue |
            Sort-Object LastWriteTime -Descending
    )

    $match = $all | Where-Object { $expected -icontains $_.Name } | Select-Object -First 1

    if ($null -ne $match) {
        return $match.FullName
    }

    if ($all.Count -eq 1) {
        return $all[0].FullName
    }

    return $null
}


function Get-ProjectInfoRootProperty {
    param(
        [Parameter(Mandatory = $true)][System.Xml.XmlDocument]$Document,
        [Parameter(Mandatory = $true)][string]$Name
    )

    $node = $Document.SelectSingleNode(
        "/*[local-name()='Project']/*[local-name()='PropertyGroup'][not(@Condition)][1]/*[local-name()='$Name']"
    )

    if ($null -eq $node) {
        return $null
    }

    $value = $node.InnerText.Trim()
    return $(if ([string]::IsNullOrWhiteSpace($value)) { $null } else { $value })
}

function Test-RadProjectBoolean {
    param([AllowEmptyString()][string]$Value)

    if ([string]::IsNullOrWhiteSpace($Value)) {
        return $false
    }

    return $Value -ieq "true" -or $Value -eq "1" -or $Value -ieq "yes"
}

function Get-ProjectInfoDeclarations {
    param(
        [Parameter(Mandatory = $true)][System.Xml.XmlDocument]$Document,
        [Parameter(Mandatory = $true)][string]$PropertyName
    )

    $rows = New-Object System.Collections.Generic.List[object]

    foreach ($node in @(
        $Document.SelectNodes(
            "/*[local-name()='Project']/*[local-name()='PropertyGroup']/*[local-name()='$PropertyName']"
        )
    )) {
        $condition = if ($node.ParentNode.HasAttribute("Condition")) {
            $node.ParentNode.GetAttribute("Condition")
        }
        else {
            $null
        }

        $rows.Add([PSCustomObject]@{
            condition = $condition
            value = $node.InnerText.Trim()
        })
    }

    return $rows.ToArray()
}

function Get-ProjectInfoCompiler {
    param(
        [Parameter(Mandatory = $true)][System.Xml.XmlDocument]$Document,
        [Parameter(Mandatory = $true)][string]$Platform,
        [Parameter(Mandatory = $true)][string]$Config
    )

    if ($Platform -ieq "Win32") {
        $selection = Get-Win32CompilerSelection `
            -Document $Document `
            -Platform $Platform `
            -Config $Config

        if ($selection.Mode -eq "Classic") {
            return [PSCustomObject]@{
                name = "BCC32"
                executable = "bcc32.exe"
                source = "BCC_UseClassicCompiler=true"
            }
        }

        if ($selection.Mode -eq "ClangWin32") {
            return [PSCustomObject]@{
                name = "BCC32C"
                executable = "bcc32c.exe"
                source = "BCC_UseClassicCompiler=false"
            }
        }

        return [PSCustomObject]@{
            name = "Win32 project default"
            executable = $null
            source = "BCC_UseClassicCompiler não definido"
        }
    }

    if ($Platform -ieq "Win64") {
        return [PSCustomObject]@{
            name = "BCC64"
            executable = "bcc64.exe"
            source = "Platform=Win64"
        }
    }

    if ($Platform -imatch '^Win64x$|^Win64Modern$') {
        return [PSCustomObject]@{
            name = "BCC64X"
            executable = "bcc64x.exe"
            source = "Platform=$Platform"
        }
    }

    return [PSCustomObject]@{
        name = "RAD toolchain"
        executable = $null
        source = "Platform=$Platform"
    }
}

function Get-ProjectInfoTarget {
    param(
        [Parameter(Mandatory = $true)][System.Xml.XmlDocument]$Document,
        [Parameter(Mandatory = $true)][string]$ProjectPath,
        [Parameter(Mandatory = $true)][string]$Platform,
        [Parameter(Mandatory = $true)][string]$Config,
        [Parameter(Mandatory = $true)][string]$ActivePlatform,
        [Parameter(Mandatory = $true)][string]$ActiveConfig
    )

    $projectDirectory = Split-Path -Parent $ProjectPath
    $compiler = Get-ProjectInfoCompiler `
        -Document $Document `
        -Platform $Platform `
        -Config $Config

    $debugLineRaw = Get-EffectiveCbprojPropertyValue `
        -Document $Document `
        -PropertyName "BCC_DebugLineNumbers" `
        -Platform $Platform `
        -Config $Config

    $sourceDebugRaw = Get-EffectiveCbprojPropertyValue `
        -Document $Document `
        -PropertyName "BCC_SourceDebuggingOn" `
        -Platform $Platform `
        -Config $Config

    $fullDebugRaw = Get-EffectiveCbprojPropertyValue `
        -Document $Document `
        -PropertyName "ILINK_FullDebugInfo" `
        -Platform $Platform `
        -Config $Config

    $disableOptRaw = Get-EffectiveCbprojPropertyValue `
        -Document $Document `
        -PropertyName "BCC_DisableOptimizations" `
        -Platform $Platform `
        -Config $Config

    $debugLine = Test-RadProjectBoolean $debugLineRaw
    $sourceDebug = Test-RadProjectBoolean $sourceDebugRaw
    $fullDebug = Test-RadProjectBoolean $fullDebugRaw
    $debuggable = $debugLine -and $sourceDebug -and $fullDebug

    $symbolFormat = "None"
    $backendHint = $null

    if ($debuggable) {
        if ($Platform -ieq "Win32") {
            $symbolFormat = "TDS"
            $backendHint = "Embarcadero Win32 debugger"
        }
        elseif ($Platform -ieq "Win64") {
            $symbolFormat = "DWARF4"
            $backendHint = "lldb-dap"
        }
        elseif ($Platform -imatch '^Win64x$|^Win64Modern$') {
            $symbolFormat = "PDB"
            $backendHint = "cppvsdbg (validar compatibilidade do PDB)"
        }
        else {
            $symbolFormat = "ToolchainSpecific"
            $backendHint = "platform-specific"
        }
    }

    $finalOutputRaw = Get-EffectiveCbprojPropertyValue `
        -Document $Document `
        -PropertyName "FinalOutputDir" `
        -Platform $Platform `
        -Config $Config

    $outputDirectory = Resolve-CbprojDirectoryValue `
        -Value $finalOutputRaw `
        -ProjectDirectory $projectDirectory `
        -Platform $Platform `
        -Config $Config

    if ([string]::IsNullOrWhiteSpace($outputDirectory)) {
        $outputDirectory = [System.IO.Path]::GetFullPath(
            (Join-Path $projectDirectory (Join-Path $Platform $Config))
        )
    }

    $outputExists = Test-Path -LiteralPath $outputDirectory -PathType Container
    $actualExe = $null

    if ($outputExists) {
        $actualExe = Find-GeneratedExecutable `
            -OutputDirectory $outputDirectory `
            -Document $Document `
            -ProjectPath $ProjectPath
    }

    $expectedNames = @(Get-ExpectedExecutableNames `
        -Document $Document `
        -ProjectPath $ProjectPath)

    $expectedExe = if ($expectedNames.Count -gt 0) {
        Join-Path $outputDirectory $expectedNames[0]
    }
    else {
        $null
    }

    $exePath = if ($null -ne $actualExe) { $actualExe } else { $expectedExe }

    $symbolPath = $null
    $symbolsEmbedded = $false

    if ($symbolFormat -eq "TDS" -and $null -ne $exePath) {
        $symbolPath = [System.IO.Path]::ChangeExtension($exePath, ".tds")
    }
    elseif ($symbolFormat -eq "PDB" -and $null -ne $exePath) {
        $symbolPath = [System.IO.Path]::ChangeExtension($exePath, ".pdb")
    }
    elseif ($symbolFormat -eq "DWARF4") {
        $symbolsEmbedded = $true
    }

    return [PSCustomObject]@{
        platform = $Platform
        config = $Config
        active = ($Platform -ieq $ActivePlatform -and $Config -ieq $ActiveConfig)
        compiler = $compiler
        debug = [PSCustomObject]@{
            debuggable = $debuggable
            symbolFormat = $symbolFormat
            backendHint = $backendHint
            properties = [PSCustomObject]@{
                BCC_DebugLineNumbers = $debugLineRaw
                BCC_SourceDebuggingOn = $sourceDebugRaw
                ILINK_FullDebugInfo = $fullDebugRaw
                BCC_DisableOptimizations = $disableOptRaw
            }
        }
        output = [PSCustomObject]@{
            finalOutputDirRaw = $finalOutputRaw
            directory = $outputDirectory
            directoryExists = [bool]$outputExists
            executable = $exePath
            executableExists = ($null -ne $exePath -and (Test-Path -LiteralPath $exePath -PathType Leaf))
            symbols = [PSCustomObject]@{
                path = $symbolPath
                exists = ($null -ne $symbolPath -and (Test-Path -LiteralPath $symbolPath -PathType Leaf))
                embeddedOrToolchainManaged = $symbolsEmbedded
            }
        }
    }
}

function Get-ProjectInfoItems {
    param(
        [Parameter(Mandatory = $true)][System.Xml.XmlDocument]$Document,
        [Parameter(Mandatory = $true)][string]$ProjectDirectory
    )

    $items = New-Object System.Collections.Generic.List[object]

    foreach ($node in @(
        $Document.SelectNodes(
            "//*[local-name()='CppCompile' or local-name()='DelphiCompile' or local-name()='DCCReference' or local-name()='None' or local-name()='FormResources'][@Include]"
        )
    )) {
        $include = $node.GetAttribute("Include")
        $extension = [System.IO.Path]::GetExtension($include).ToLowerInvariant()

        if ($extension -notin @(".cpp", ".h", ".hpp", ".pas", ".dfm")) {
            continue
        }

        $physical = Resolve-ProjectItemPhysicalPath `
            -Include $include `
            -ProjectDirectory $ProjectDirectory

        $dependent = $node.SelectSingleNode("./*[local-name()='DependentOn']")
        $virtualFolder = $null

        if ($node -is [System.Xml.XmlElement]) {
            $virtualFolder = Get-ProjectItemVirtualFolderPath `
                -Document $Document `
                -Node $node
        }

        $items.Add([PSCustomObject]@{
            itemType = $node.LocalName
            include = $include
            physicalPath = $physical
            exists = ($null -ne $physical -and (Test-Path -LiteralPath $physical -PathType Leaf))
            extension = $extension
            inBuild = ($node.LocalName -in @("CppCompile", "DelphiCompile", "DCCReference"))
            dependentOn = $(if ($null -eq $dependent) { $null } else { $dependent.InnerText.Trim() })
            virtualFolder = $virtualFolder
        })
    }

    return $items.ToArray()
}

function Get-ProjectInfoRadEnvironment {
    $installations = @(Get-RadStudioInstallations)
    $selected = $null
    $source = $null

    foreach ($candidate in @(
        [PSCustomObject]@{ source = "RAD_BDS"; path = $env:RAD_BDS },
        [PSCustomObject]@{ source = "BDS"; path = $env:BDS }
    )) {
        if ([string]::IsNullOrWhiteSpace($candidate.path)) {
            continue
        }

        try {
            $fullPath = [System.IO.Path]::GetFullPath($candidate.path.Trim().TrimEnd("\"))
        }
        catch {
            continue
        }

        $match = $installations |
            Where-Object { $_.RootDir -ieq $fullPath } |
            Select-Object -First 1

        if ($null -ne $match) {
            $selected = $match
            $source = $candidate.source
            break
        }
    }

    if ($null -eq $selected -and $installations.Count -eq 1) {
        $selected = $installations[0]
        $source = "single-installed-version"
    }

    return [PSCustomObject]@{
        selectionRequired = ($installations.Count -gt 1 -and $null -eq $selected)
        selectionSource = $source
        selected = $(if ($null -eq $selected) {
            $null
        } else {
            [PSCustomObject]@{
                version = $selected.Version
                rootDir = $selected.RootDir
                rsVars = $selected.RsVars
                bdsExe = $selected.BdsExe
                cppBuilderVersion = $selected.CppBuilderVersion
            }
        })
        installations = @(
            $installations | ForEach-Object {
                [PSCustomObject]@{
                    version = $_.Version
                    rootDir = $_.RootDir
                    hasIde = [bool]$_.HasIde
                    discoverySource = $_.Source
                    selected = ($null -ne $selected -and $_.RootDir -ieq $selected.RootDir)
                    cppBuilderVersion = $_.CppBuilderVersion
                }
            }
        )
    }
}

function Get-RadVersionsInfo {
    $radEnvironment = Get-ProjectInfoRadEnvironment
    $installations = @(Get-RadStudioInstallations)

    $selectedRoot = $null
    if ($null -ne $radEnvironment.selected) {
        $selectedRoot = [string]$radEnvironment.selected.rootDir
    }

    $rows = @(
        $installations |
            Sort-Object {
                try {
                    [version]$_.Version
                }
                catch {
                    [version]"0.0"
                }
            } -Descending |
            ForEach-Object {
                $metadata = $_.CppBuilderVersion
                $known = $null -ne $metadata

                [PSCustomObject]@{
                    version = $_.Version
                    rootDir = $_.RootDir
                    rsVars = $_.RsVars
                    bdsExe = $_.BdsExe
                    hasIde = [bool]$_.HasIde
                    discoverySource = $_.Source
                    selected = (
                        -not [string]::IsNullOrWhiteSpace($selectedRoot) -and
                        $_.RootDir -ieq $selectedRoot
                    )
                    catalogKnown = $known
                    cppBuilderVersion = $metadata
                }
            }
    )

    return [PSCustomObject]@{
        schemaVersion = 1
        command = "rad-versions"
        ok = $true
        environment = [PSCustomObject]@{
            rad = [PSCustomObject]@{
                selectionRequired = [bool]$radEnvironment.selectionRequired
                selectionSource = $radEnvironment.selectionSource
                selected = $radEnvironment.selected
                installations = $rows
            }
        }
    }
}

function Show-RadVersionsHuman {
    param(
        [Parameter(Mandatory = $true)][object]$Info
    )

    $installations = @($Info.environment.rad.installations)

    Write-Host ""
    Write-Host "Builder Bridge BR - RAD Studio / C++Builder Versions" -ForegroundColor White
    Write-Host "=====================================================" -ForegroundColor White
    Write-Host ""

    if ($installations.Count -eq 0) {
        Write-Host "Nenhuma instalação utilizável do RAD Studio/C++Builder foi detectada." -ForegroundColor Yellow
        return
    }

    $rows = @(
        $installations | ForEach-Object {
            $metadata = $_.cppBuilderVersion

            $commercialName = ""
            $codename = ""
            $year = ""
            $observations = ""

            if ($null -ne $metadata) {
                $property = $metadata.PSObject.Properties["nome_comercial"]
                if ($null -ne $property -and $null -ne $property.Value) {
                    $commercialName = ([string]$property.Value).Trim()
                }

                $property = $metadata.PSObject.Properties["codinome"]
                if ($null -ne $property -and $null -ne $property.Value) {
                    $codename = ([string]$property.Value).Trim()
                }

                $property = $metadata.PSObject.Properties["ano_lancamento"]
                if ($null -ne $property -and $null -ne $property.Value) {
                    $year = [string]$property.Value
                }

                $property = $metadata.PSObject.Properties["observacoes"]
                if ($null -ne $property -and $null -ne $property.Value) {
                    $observations = ([string]$property.Value).Trim()
                }
            }

            if ([string]::IsNullOrWhiteSpace($commercialName)) {
                $commercialName = "RAD Studio $($_.version)"
            }

            [PSCustomObject]@{
                "Padrão" = $(if ($_.selected) { "*" } else { "" })
                "Studio" = $_.version
                "C++Builder" = $commercialName
                "Codinome" = $(if ([string]::IsNullOrWhiteSpace($codename)) { "-" } else { $codename })
                "Ano" = $(if ([string]::IsNullOrWhiteSpace($year)) { "-" } else { $year })
                "IDE" = $(if ($_.hasIde) { "Sim" } else { "Não" })
                "Origem" = $_.discoverySource
                "Caminho" = $_.rootDir
                "Observações" = $(if ([string]::IsNullOrWhiteSpace($observations)) { "-" } else { $observations })
            }
        }
    )

    $rows |
        Format-Table `
            -Property "Padrão", "Studio", "C++Builder", "Codinome", "Ano", "IDE", "Origem", "Caminho", "Observações" `
            -Wrap `
            -AutoSize |
        Out-Host

    Write-Host "* = instalação selecionada por RAD_BDS/BDS ou única instalação detectada" -ForegroundColor DarkGray

    if ($Info.environment.rad.selectionRequired) {
        Write-Host "Há múltiplas instalações e nenhuma versão padrão foi selecionada por RAD_BDS/BDS." -ForegroundColor Yellow
    }
}

function Get-ProjectInfo {
    param(
        [Parameter(Mandatory = $true)][System.Xml.XmlDocument]$Document,
        [Parameter(Mandatory = $true)][string]$ProjectPath,
        [AllowNull()][object]$DotEnvInfo
    )

    $projectDirectory = Split-Path -Parent $ProjectPath
    $activePlatform = Resolve-Platform -Document $Document -RequestedPlatform $null
    $activeConfig = Resolve-BuildConfiguration `
        -Document $Document `
        -RequestedConfig $null `
        -Platform $activePlatform

    $matrix = @(Get-PlatformConfigMatrix -Document $Document)

    if ($matrix.Count -eq 0) {
        $tmp = New-Object System.Collections.Generic.List[object]

        foreach ($platform in @(Get-ConfiguredPlatforms -Document $Document)) {
            foreach ($config in @(Get-ConfiguredBuildConfigurations -Document $Document)) {
                $tmp.Add([PSCustomObject]@{ Platform = $platform; Config = $config })
            }
        }

        $matrix = $tmp.ToArray()
    }

    $targets = New-Object System.Collections.Generic.List[object]

    foreach ($entry in $matrix) {
        $targets.Add((Get-ProjectInfoTarget `
            -Document $Document `
            -ProjectPath $ProjectPath `
            -Platform $entry.Platform `
            -Config $entry.Config `
            -ActivePlatform $activePlatform `
            -ActiveConfig $activeConfig))
    }

    $items = @(Get-ProjectInfoItems -Document $Document -ProjectDirectory $projectDirectory)
    $virtualFolders = @(Get-CbprojVirtualFolders -Document $Document)

    $headers = New-Object System.Collections.Generic.HashSet[string](
        [System.StringComparer]::OrdinalIgnoreCase
    )

    foreach ($item in $items) {
        if ($item.extension -in @(".h", ".hpp")) {
            [void]$headers.Add($item.include)
        }

        if (-not [string]::IsNullOrWhiteSpace($item.dependentOn)) {
            $depExt = [System.IO.Path]::GetExtension($item.dependentOn)
            if ($depExt -in @(".h", ".hpp")) {
                [void]$headers.Add($item.dependentOn)
            }
        }
    }

    $targetArray = $targets.ToArray()

    $radEnvironment = Get-ProjectInfoRadEnvironment
    $toolchainEnvironment = $null

    if (
        $null -ne $radEnvironment.selected -and
        -not [string]::IsNullOrWhiteSpace(
            [string]$radEnvironment.selected.rsVars
        )
    ) {
        $toolchainEnvironment = Get-RadToolchainEnvironmentSnapshot `
            -RsVarsPath $radEnvironment.selected.rsVars `
            -Import
    }

    return [PSCustomObject]@{
        schemaVersion = 1
        command = "project-info"
        ok = $true
        project = [PSCustomObject]@{
            path = $ProjectPath
            directory = $projectDirectory
            name = [System.IO.Path]::GetFileNameWithoutExtension($ProjectPath)
            guid = Get-ProjectInfoRootProperty -Document $Document -Name "ProjectGuid"
            projectVersion = Get-ProjectInfoRootProperty -Document $Document -Name "ProjectVersion"
            frameworkType = Get-ProjectInfoRootProperty -Document $Document -Name "FrameworkType"
            appType = Get-ProjectInfoRootProperty -Document $Document -Name "AppType"
            mainSource = Get-ProjectInfoRootProperty -Document $Document -Name "MainSource"
            active = [PSCustomObject]@{
                platform = $activePlatform
                config = $activeConfig
            }
        }
        environment = [PSCustomObject]@{
            dotEnv = $(if ($null -eq $DotEnvInfo) {
                $null
            } else {
                [PSCustomObject]@{
                    path = $DotEnvInfo.Path
                    directory = $DotEnvInfo.Directory
                }
            })
            rad = $radEnvironment
            toolchain = $toolchainEnvironment
        }
        targets = $targetArray
        activeTarget = $targetArray | Where-Object { $_.active } | Select-Object -First 1
        files = [PSCustomObject]@{
            cpp = @($items | Where-Object { $_.extension -eq ".cpp" }).Count
            headers = $headers.Count
            pascal = @($items | Where-Object { $_.extension -eq ".pas" }).Count
            dfm = @($items | Where-Object { $_.extension -eq ".dfm" }).Count
            virtualFolders = $virtualFolders.Count
            virtualFolderItems = @(
                $virtualFolders | ForEach-Object {
                    $physicalPath = Join-Path $projectDirectory $_.Path
                    [PSCustomObject]@{
                        path = $_.Path
                        name = $_.Name
                        id = $_.ID
                        physicalPath = $physicalPath
                        physicalExists = (Test-Path -LiteralPath $physicalPath -PathType Container)
                    }
                }
            )
            items = $items
        }
        cppEnvironment = [PSCustomObject]@{
            includePathDeclarations = @(Get-ProjectInfoDeclarations -Document $Document -PropertyName "IncludePath")
            bccIncludePathDeclarations = @(Get-ProjectInfoDeclarations -Document $Document -PropertyName "BCC_IncludePath")
            bccDefineDeclarations = @(Get-ProjectInfoDeclarations -Document $Document -PropertyName "BCC_Define")
            dccDefineDeclarations = @(Get-ProjectInfoDeclarations -Document $Document -PropertyName "DCC_Define")
            pchDeclarations = @(Get-ProjectInfoDeclarations -Document $Document -PropertyName "BCC_PCHName_Clang")
        }
    }
}

function Show-ProjectInfoHuman {
    param([Parameter(Mandatory = $true)][object]$Info)

    Write-Host ""
    Write-Host "Builder Bridge BR - Project Info" -ForegroundColor White
    Write-Host "================================" -ForegroundColor White
    Write-Host ""
    Write-Host ("Projeto     : {0}" -f $Info.project.path)
    Write-Host ("GUID        : {0}" -f $Info.project.guid)
    Write-Host ("Versão      : {0}" -f $Info.project.projectVersion)
    Write-Host ("Tipo        : {0} / {1}" -f $Info.project.frameworkType, $Info.project.appType)
    Write-Host ("Main Source : {0}" -f $Info.project.mainSource)
    Write-Host ("Ativo       : {0} / {1}" -f $Info.project.active.platform, $Info.project.active.config)

    Write-Host ""
    Write-Host "RAD Studio / C++Builder" -ForegroundColor White
    Write-Host "-----------------------" -ForegroundColor White

    if ($Info.environment.rad.installations.Count -eq 0) {
        Write-Host "Nenhuma instalação detectada." -ForegroundColor Yellow
    }
    else {
        foreach ($installation in $Info.environment.rad.installations) {
            $mark = if ($installation.selected) { "*" } else { " " }
            $identity = Format-RadStudioInstallationIdentity -Installation $installation
            Write-Host ("{0} {1}" -f $mark, $identity)
            Write-Host ("    {0}" -f $installation.rootDir) -ForegroundColor DarkGray
        }

        if ($Info.environment.rad.selectionRequired) {
            Write-Host "Há múltiplas versões e RAD_BDS/BDS ainda não escolheu uma." -ForegroundColor Yellow
        }
    }

    Write-Host ""
    Write-Host "Targets" -ForegroundColor White
    Write-Host "-------" -ForegroundColor White

    @(
        $Info.targets | ForEach-Object {
            [PSCustomObject]@{
                Platform = $(if ($_.active) { "$($_.platform)*" } else { $_.platform })
                Config = $(if ($_.active) { "$($_.config)*" } else { $_.config })
                Compiler = $_.compiler.name
                Debug = $(if ($_.debug.debuggable) { "Sim" } else { "Não" })
                Symbols = $_.debug.symbolFormat
                Output = $_.output.directory
            }
        }
    ) | Format-Table Platform, Config, Compiler, Debug, Symbols, Output -AutoSize | Out-Host

    Write-Host "* = target ativo" -ForegroundColor DarkGray
    Write-Host ""
    Write-Host (
        "Arquivos: CPP={0} | Headers={1} | PAS={2} | DFM={3} | VFOLDER={4}" -f `
        $Info.files.cpp, $Info.files.headers, $Info.files.pascal,
        $Info.files.dfm, $Info.files.virtualFolders
    )

    if ($null -ne $Info.activeTarget) {
        Write-Host ""
        Write-Host "Target ativo" -ForegroundColor White
        Write-Host "------------" -ForegroundColor White
        Write-Host ("Compiler : {0}" -f $Info.activeTarget.compiler.name)
        Write-Host ("Depurável: {0}" -f $(if ($Info.activeTarget.debug.debuggable) { "Sim" } else { "Não" }))
        Write-Host ("Símbolos : {0}" -f $Info.activeTarget.debug.symbolFormat)
        Write-Host ("Backend   : {0}" -f $Info.activeTarget.debug.backendHint)
        Write-Host ("Output    : {0}" -f $Info.activeTarget.output.directory)
        Write-Host ("EXE       : {0}" -f $Info.activeTarget.output.executable)
    }

    Write-Host ""
    Write-Host ("IncludePath declarations     : {0}" -f $Info.cppEnvironment.includePathDeclarations.Count)
    Write-Host ("BCC_IncludePath declarations : {0}" -f $Info.cppEnvironment.bccIncludePathDeclarations.Count)
    Write-Host ""
    Write-Host "Use --project-info --json para o contrato completo da extensão." -ForegroundColor Cyan
}



function ConvertTo-ForwardSlashPath {
    param(
        [AllowEmptyString()]
        [string]$Path
    )

    if ([string]::IsNullOrWhiteSpace($Path)) {
        return $Path
    }

    return $Path.Replace("\", "/")
}

function Backup-BuilderBridgeGeneratedFile {
    param(
        [Parameter(Mandatory = $true)][string]$Path
    )

    if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) {
        return $null
    }

    $stamp = Get-Date -Format "yyyyMMdd-HHmmss"
    $backup = "$Path.builder-bridge-$stamp.bak"

    Copy-Item `
        -LiteralPath $Path `
        -Destination $backup `
        -Force

    Write-RadInfo "Backup    : $backup"
    return $backup
}

function Write-BuilderBridgeUtf8File {
    param(
        [Parameter(Mandatory = $true)][string]$Path,
        [Parameter(Mandatory = $true)][AllowEmptyString()][string]$Content
    )

    $directory = Split-Path -Parent $Path

    if (-not (Test-Path -LiteralPath $directory -PathType Container)) {
        New-Item `
            -ItemType Directory `
            -Path $directory `
            -Force |
            Out-Null
    }

    [System.IO.File]::WriteAllText(
        $Path,
        $Content,
        [System.Text.UTF8Encoding]::new($false)
    )
}

function Get-BuilderBridgeWorkspaceRoot {
    param(
        [Parameter(Mandatory = $true)][string]$ProjectPath
    )

    if (
        -not [string]::IsNullOrWhiteSpace($env:RAD_WORKSPACE_ROOT) -and
        (Test-Path -LiteralPath $env:RAD_WORKSPACE_ROOT -PathType Container)
    ) {
        return [System.IO.Path]::GetFullPath($env:RAD_WORKSPACE_ROOT)
    }

    if (-not [string]::IsNullOrWhiteSpace($env:RAD_GROUPPROJ)) {
        try {
            $groupPath = Resolve-RadEnvironmentFilePath `
                -Value $env:RAD_GROUPPROJ

            if (Test-Path -LiteralPath $groupPath -PathType Leaf) {
                return Split-Path -Parent $groupPath
            }
        }
        catch {
        }
    }

    if (
        -not [string]::IsNullOrWhiteSpace($env:VSCODE_CWD) -and
        (Test-Path -LiteralPath $env:VSCODE_CWD -PathType Container)
    ) {
        return [System.IO.Path]::GetFullPath($env:VSCODE_CWD)
    }

    return Split-Path -Parent $ProjectPath
}

function Get-RadToolchainEnvironmentSnapshot {
    param(
        [string]$RsVarsPath,
        [switch]$Import
    )

    if (
        $Import -and
        -not [string]::IsNullOrWhiteSpace($RsVarsPath)
    ) {
        Import-RadEnvironment -RsVarsPath $RsVarsPath
    }

    $names = @(
        "BDS",
        "BDSBIN",
        "BDSINCLUDE",
        "BDSLIB",
        "BDSCOMMONDIR",
        "BDSPLATFORMSDKSDIR",
        "FrameworkDir",
        "FrameworkVersion",
        "WindowsSdkDir",
        "UniversalCRTSdkDir",
        "UCRTVersion",
        "INCLUDE"
    )

    $result = [ordered]@{}

    foreach ($name in $names) {
        $value = [Environment]::GetEnvironmentVariable(
            $name,
            [EnvironmentVariableTarget]::Process
        )

        if (-not [string]::IsNullOrWhiteSpace($value)) {
            $result[$name] = $value
        }
    }

    # Algumas gerações de rsvars não expõem todos estes aliases.
    # Deriva somente quando o BDS real já foi obtido do rsvars.
    if ($result.Contains("BDS")) {
        $bds = [string]$result["BDS"]

        if (-not $result.Contains("BDSBIN")) {
            $result["BDSBIN"] = Join-Path $bds "bin"
        }

        if (-not $result.Contains("BDSINCLUDE")) {
            $result["BDSINCLUDE"] = Join-Path $bds "include"
        }

        if (-not $result.Contains("BDSLIB")) {
            $result["BDSLIB"] = Join-Path $bds "lib"
        }
    }

    return [PSCustomObject]$result
}

function Test-BuilderBridgeCbprojCondition {
    param(
        [AllowEmptyString()][string]$Condition,
        [Parameter(Mandatory = $true)][string]$Platform,
        [Parameter(Mandatory = $true)][string]$Config,
        [AllowEmptyString()][string]$ConfigKey
    )

    if ([string]::IsNullOrWhiteSpace($Condition)) {
        return $true
    }

    $tokens = @(
        [regex]::Matches(
            $Condition,
            '\$\((?<name>[A-Za-z0-9_]+)\)'
        ) |
            ForEach-Object {
                $_.Groups["name"].Value
            }
    )

    foreach ($token in $tokens) {
        if ($token -imatch '^Base_(?<platform>.+)$') {
            if ($Matches["platform"] -ine $Platform) {
                return $false
            }

            continue
        }

        if ($token -imatch '^Cfg_\d+(?:_(?<platform>.+))?$') {
            if ([string]::IsNullOrWhiteSpace($ConfigKey)) {
                continue
            }

            $expectedConfig = $ConfigKey
            $expectedSpecific = $ConfigKey + "_" + $Platform

            if (
                $token -ine $expectedConfig -and
                $token -ine $expectedSpecific
            ) {
                return $false
            }

            if (
                $Matches.ContainsKey("platform") -and
                -not [string]::IsNullOrWhiteSpace($Matches["platform"]) -and
                $Matches["platform"] -ine $Platform
            ) {
                return $false
            }

            continue
        }
    }

    if (
        $Condition.IndexOf(
            '$(Platform)',
            [System.StringComparison]::OrdinalIgnoreCase
        ) -ge 0 -and
        $Condition.IndexOf(
            $Platform,
            [System.StringComparison]::OrdinalIgnoreCase
        ) -lt 0
    ) {
        return $false
    }

    if (
        $Condition.IndexOf(
            '$(Config)',
            [System.StringComparison]::OrdinalIgnoreCase
        ) -ge 0 -and
        $Condition.IndexOf(
            $Config,
            [System.StringComparison]::OrdinalIgnoreCase
        ) -lt 0
    ) {
        return $false
    }

    return $true
}

function Get-BuilderBridgeAccumulatedProperty {
    param(
        [Parameter(Mandatory = $true)][System.Xml.XmlDocument]$Document,
        [Parameter(Mandatory = $true)][string]$PropertyName,
        [Parameter(Mandatory = $true)][string]$ProjectDirectory,
        [Parameter(Mandatory = $true)][string]$Platform,
        [Parameter(Mandatory = $true)][string]$Config
    )

    $configKey = Get-BuildConfigurationKey `
        -Document $Document `
        -Config $Config

    $current = ""

    foreach ($node in @(
        $Document.SelectNodes(
            "/*[local-name()='Project']/*[local-name()='PropertyGroup']/*[local-name()='$PropertyName']"
        )
    )) {
        $parent = $node.ParentNode

        $parentCondition = if (
            $null -ne $parent -and
            $parent.HasAttribute("Condition")
        ) {
            $parent.GetAttribute("Condition")
        }
        else {
            ""
        }

        $nodeCondition = if ($node.HasAttribute("Condition")) {
            $node.GetAttribute("Condition")
        }
        else {
            ""
        }

        if (-not (
            Test-BuilderBridgeCbprojCondition `
                -Condition $parentCondition `
                -Platform $Platform `
                -Config $Config `
                -ConfigKey $configKey
        )) {
            continue
        }

        if (-not (
            Test-BuilderBridgeCbprojCondition `
                -Condition $nodeCondition `
                -Platform $Platform `
                -Config $Config `
                -ConfigKey $configKey
        )) {
            continue
        }

        $raw = $node.InnerText.Trim()

        $raw = [regex]::Replace(
            $raw,
            '\$\(' + [regex]::Escape($PropertyName) + '\)',
            [System.Text.RegularExpressions.MatchEvaluator]{
                param($match)

                return $current
            },
            [System.Text.RegularExpressions.RegexOptions]::IgnoreCase
        )

        $current = Expand-CbprojValue `
            -Value $raw `
            -ProjectDirectory $ProjectDirectory `
            -Platform $Platform `
            -Config $Config
    }

    return $current
}

function Split-BuilderBridgePathList {
    param(
        [AllowEmptyString()][string]$Value
    )

    $result = New-Object System.Collections.Generic.List[string]

    if ([string]::IsNullOrWhiteSpace($Value)) {
        return $result.ToArray()
    }

    foreach ($part in $Value.Split(";")) {
        $item = $part.Trim().Trim('"')

        if (
            [string]::IsNullOrWhiteSpace($item) -or
            $item.Contains('$(')
        ) {
            continue
        }

        if (-not ($result -icontains $item)) {
            $result.Add($item)
        }
    }

    return $result.ToArray()
}

function Resolve-BuilderBridgeIncludeDirectory {
    param(
        [Parameter(Mandatory = $true)][string]$Value,
        [Parameter(Mandatory = $true)][string]$ProjectDirectory
    )

    $trimmed = $Value.Trim().Trim('"')

    if ([string]::IsNullOrWhiteSpace($trimmed)) {
        return $null
    }

    try {
        if ([System.IO.Path]::IsPathRooted($trimmed)) {
            return [System.IO.Path]::GetFullPath($trimmed)
        }

        return [System.IO.Path]::GetFullPath(
            (Join-Path $ProjectDirectory $trimmed)
        )
    }
    catch {
        return $null
    }
}

function Test-BuilderBridgePathInside {
    param(
        [Parameter(Mandatory = $true)][string]$Candidate,
        [AllowEmptyString()][string]$Root
    )

    if ([string]::IsNullOrWhiteSpace($Root)) {
        return $false
    }

    try {
        $candidateFull = [System.IO.Path]::GetFullPath(
            $Candidate
        ).TrimEnd("\") + "\"

        $rootFull = [System.IO.Path]::GetFullPath(
            $Root
        ).TrimEnd("\") + "\"

        return $candidateFull.StartsWith(
            $rootFull,
            [System.StringComparison]::OrdinalIgnoreCase
        )
    }
    catch {
        return $false
    }
}

function ConvertTo-BuilderBridgeCppVariablePath {
    param(
        [Parameter(Mandatory = $true)][string]$Path,
        [Parameter(Mandatory = $true)][string]$WorkspaceRoot,
        [AllowNull()][object]$ToolchainEnvironment
    )

    $full = try {
        [System.IO.Path]::GetFullPath($Path)
    }
    catch {
        return ConvertTo-ForwardSlashPath -Path $Path
    }

    if (
        Test-BuilderBridgePathInside `
            -Candidate $full `
            -Root $WorkspaceRoot
    ) {
        $relative = Get-RelativePathCompat `
            -BasePath $WorkspaceRoot `
            -TargetPath $full

        if ($relative -eq ".") {
            return '${workspaceFolder}'
        }

        return (
            '${workspaceFolder}/' +
            (ConvertTo-ForwardSlashPath -Path $relative)
        )
    }

    if ($null -ne $ToolchainEnvironment) {
        foreach ($name in @(
            "BDSINCLUDE",
            "BDSLIB",
            "BDSBIN",
            "BDSCOMMONDIR",
            "BDS"
        )) {
            $property = $ToolchainEnvironment.PSObject.Properties[$name]

            if (
                $null -eq $property -or
                [string]::IsNullOrWhiteSpace([string]$property.Value)
            ) {
                continue
            }

            $root = [string]$property.Value

            if (
                Test-BuilderBridgePathInside `
                    -Candidate $full `
                    -Root $root
            ) {
                $relative = Get-RelativePathCompat `
                    -BasePath $root `
                    -TargetPath $full

                $prefix = '${' + $name + '}'

                if ($relative -eq ".") {
                    return $prefix
                }

                return (
                    $prefix + "/" +
                    (ConvertTo-ForwardSlashPath -Path $relative)
                )
            }
        }
    }

    return ConvertTo-ForwardSlashPath -Path $full
}

function Get-BuilderBridgeObjectPropertyString {
    param(
        [AllowNull()][object]$Object,
        [Parameter(Mandatory = $true)][string]$Name
    )

    if ($null -eq $Object) {
        return ""
    }

    $property = $Object.PSObject.Properties[$Name]

    if (
        $null -eq $property -or
        $null -eq $property.Value
    ) {
        return ""
    }

    return [string]$property.Value
}

function Add-BuilderBridgeUniqueString {
    param(
        [Parameter(Mandatory = $true)]
        [AllowEmptyCollection()]
        [System.Collections.Generic.List[string]]$List,

        [AllowEmptyString()]
        [string]$Value
    )

    if ([string]::IsNullOrWhiteSpace($Value)) {
        return
    }

    if (-not ($List -icontains $Value)) {
        $List.Add($Value)
    }
}

function Get-BuilderBridgeStandardRadIncludeDirectories {
    param(
        [Parameter(Mandatory = $true)][string]$Platform,
        [Parameter(Mandatory = $true)][string]$Config,
        [Parameter(Mandatory = $true)][object]$ToolchainEnvironment
    )

    $result = New-Object System.Collections.Generic.List[string]

    $bdsInclude = Get-BuilderBridgeObjectPropertyString `
        -Object $ToolchainEnvironment `
        -Name "BDSINCLUDE"

    $bdsCommon = Get-BuilderBridgeObjectPropertyString `
        -Object $ToolchainEnvironment `
        -Name "BDSCOMMONDIR"

    if (-not [string]::IsNullOrWhiteSpace($bdsInclude)) {
        foreach ($relative in @(
            "",
            "dinkumware64",
            "windows\crtl",
            "windows\crtl\sys",
            "windows\sdk",
            "windows\sdk\atl",
            "windows\sdk\idl",
            "windows\rtl",
            "windows\vcl",
            "windows\vcl\design",
            "windows\fmx",
            "System"
        )) {
            $candidate = if ([string]::IsNullOrWhiteSpace($relative)) {
                $bdsInclude
            }
            else {
                Join-Path $bdsInclude $relative
            }

            if (
                Test-Path `
                    -LiteralPath $candidate `
                    -PathType Container
            ) {
                Add-BuilderBridgeUniqueString `
                    -List $result `
                    -Value ([System.IO.Path]::GetFullPath($candidate))
            }
        }
    }

    if (-not [string]::IsNullOrWhiteSpace($bdsCommon)) {
        $hppRoot = Join-Path $bdsCommon "hpp"

        foreach ($platformName in @(
            $Platform,
            $Platform + "x",
            $Platform + "X"
        )) {
            $candidate = Join-Path $hppRoot $platformName

            if (
                Test-Path `
                    -LiteralPath $candidate `
                    -PathType Container
            ) {
                Add-BuilderBridgeUniqueString `
                    -List $result `
                    -Value ([System.IO.Path]::GetFullPath($candidate))
            }
        }
    }

    return $result.ToArray()
}


function Get-BuilderBridgePreprocessedProjectDocument {
    param(
        [Parameter(Mandatory = $true)][System.Xml.XmlDocument]$Document,
        [Parameter(Mandatory = $true)][string]$ProjectPath,
        [Parameter(Mandatory = $true)][string]$Platform,
        [Parameter(Mandatory = $true)][string]$Config
    )

    $msbuild = Get-Command "MSBuild.exe" -ErrorAction SilentlyContinue

    if ($null -eq $msbuild) {
        Write-RadWarn "MSBuild.exe não encontrado para pré-processar a árvore de dependências; usando somente o cbproj original."
        return $Document
    }

    $tempPath = Join-Path `
        ([System.IO.Path]::GetTempPath()) `
        ("builder-bridge-deps-{0}-{1}.xml" -f `
            [guid]::NewGuid().ToString("N"), `
            [System.Diagnostics.Process]::GetCurrentProcess().Id)

    try {
        $arguments = Get-MSBuildBaseArguments `
            -Document $Document `
            -ProjectPath $ProjectPath `
            -Platform $Platform `
            -Config $Config

        $arguments.Add("/pp:$tempPath")
        $arguments.Add("/nr:false")

        # /pp não compila o projeto: ele apenas agrega o cbproj e todos os
        # .props/.targets importados. Isso permite enxergar caminhos trazidos
        # por componentes e packages instalados sem adivinhar fabricante.
        $output = @(& $msbuild.Source @($arguments) 2>&1)
        $exitCode = $LASTEXITCODE

        if (
            $exitCode -ne 0 -or
            -not (Test-Path -LiteralPath $tempPath -PathType Leaf)
        ) {
            $firstLine = @(
                $output |
                    Where-Object {
                        -not [string]::IsNullOrWhiteSpace([string]$_)
                    } |
                    Select-Object -First 1
            ) -join ""

            Write-RadWarn (
                "MSBuild /pp falhou para {0}/{1}; usando somente o cbproj original.{2}" -f `
                $Platform, `
                $Config, `
                $(if ([string]::IsNullOrWhiteSpace($firstLine)) { "" } else { " $firstLine" })
            )

            return $Document
        }

        $xmlText = [System.IO.File]::ReadAllText($tempPath)
        $evaluated = New-Object System.Xml.XmlDocument
        $evaluated.PreserveWhitespace = $true
        $evaluated.LoadXml($xmlText)

        Write-RadInfo (
            "Dependências: MSBuild /pp carregou cbproj + imports para {0}/{1}." -f `
            $Platform, `
            $Config
        )

        return $evaluated
    }
    catch {
        Write-RadWarn (
            "Não foi possível pré-processar as dependências para {0}/{1}: {2}. Usando o cbproj original." -f `
            $Platform, `
            $Config, `
            $_.Exception.Message
        )

        return $Document
    }
    finally {
        Remove-Item -LiteralPath $tempPath -Force -ErrorAction SilentlyContinue
    }
}

function Get-BuilderBridgeDependencyDirectories {
    param(
        [Parameter(Mandatory = $true)][System.Xml.XmlDocument]$Document,
        [Parameter(Mandatory = $true)][string]$ProjectDirectory,
        [Parameter(Mandatory = $true)][string]$Platform,
        [Parameter(Mandatory = $true)][string]$Config
    )

    $result = New-Object System.Collections.Generic.List[string]
    $configKey = Get-BuildConfigurationKey `
        -Document $Document `
        -Config $Config

    # Não há uma lista fixa de vendors. Procuramos propriedades de busca
    # resultantes da árvore MSBuild já agregada. Isso cobre caminhos trazidos
    # por FastReport/TMS/IPWorks/Boost/GetIt e outros componentes, desde que
    # façam parte do ambiente de build do projeto.
    foreach ($node in @(
        $Document.SelectNodes(
            "//*[local-name()='PropertyGroup']/*"
        )
    )) {
        $name = [string]$node.LocalName

        if (
            $name -notmatch '(?i)(IncludePath|UnitSearchPath|LibraryPath|LibPath|SearchPath)$'
        ) {
            continue
        }

        $parent = $node.ParentNode
        $parentCondition = if (
            $null -ne $parent -and
            $parent.Attributes -and
            $null -ne $parent.Attributes["Condition"]
        ) {
            [string]$parent.Attributes["Condition"].Value
        }
        else {
            ""
        }

        $nodeCondition = if (
            $node.Attributes -and
            $null -ne $node.Attributes["Condition"]
        ) {
            [string]$node.Attributes["Condition"].Value
        }
        else {
            ""
        }

        if (-not (
            Test-BuilderBridgeCbprojCondition `
                -Condition $parentCondition `
                -Platform $Platform `
                -Config $Config `
                -ConfigKey $configKey
        )) {
            continue
        }

        if (-not (
            Test-BuilderBridgeCbprojCondition `
                -Condition $nodeCondition `
                -Platform $Platform `
                -Config $Config `
                -ConfigKey $configKey
        )) {
            continue
        }

        $expanded = Expand-CbprojValue `
            -Value ([string]$node.InnerText) `
            -ProjectDirectory $ProjectDirectory `
            -Platform $Platform `
            -Config $Config

        foreach ($value in @(Split-BuilderBridgePathList -Value $expanded)) {
            $resolved = Resolve-BuilderBridgeIncludeDirectory `
                -Value $value `
                -ProjectDirectory $ProjectDirectory

            if (
                -not [string]::IsNullOrWhiteSpace($resolved) -and
                (Test-Path -LiteralPath $resolved -PathType Container)
            ) {
                Add-BuilderBridgeUniqueString -List $result -Value $resolved
            }
        }
    }

    # Alguns componentes aparecem no projeto como artefatos de package/lib e
    # não repetem explicitamente a pasta como IncludePath. O diretório do
    # artefato é útil como raiz adicional, principalmente quando o vendor
    # instala .hpp e .bpi/.lib lado a lado.
    foreach ($item in @(
        $Document.SelectNodes(
            "//*[local-name()='ItemGroup']/*[@Include]"
        )
    )) {
        $include = [string]$item.GetAttribute("Include")

        if ([string]::IsNullOrWhiteSpace($include)) {
            continue
        }

        $expanded = Expand-CbprojValue `
            -Value $include `
            -ProjectDirectory $ProjectDirectory `
            -Platform $Platform `
            -Config $Config

        if (
            [string]::IsNullOrWhiteSpace($expanded) -or
            $expanded.Contains('$(') -or
            $expanded.Contains('*')
        ) {
            continue
        }

        try {
            $candidate = if ([System.IO.Path]::IsPathRooted($expanded)) {
                [System.IO.Path]::GetFullPath($expanded)
            }
            else {
                [System.IO.Path]::GetFullPath(
                    (Join-Path $ProjectDirectory $expanded)
                )
            }

            if (-not (Test-Path -LiteralPath $candidate -PathType Leaf)) {
                continue
            }

            $extension = [System.IO.Path]::GetExtension($candidate)

            if (
                $extension -notin @(
                    '.h', '.hpp', '.hh', '.hxx',
                    '.bpi', '.lib', '.a', '.dcp', '.bpl'
                )
            ) {
                continue
            }

            Add-BuilderBridgeUniqueString `
                -List $result `
                -Value (Split-Path -Parent $candidate)
        }
        catch {
            continue
        }
    }

    return $result.ToArray()
}

function Get-BuilderBridgeTargetIncludes {
    param(
        [Parameter(Mandatory = $true)][System.Xml.XmlDocument]$Document,
        [System.Xml.XmlDocument]$EvaluatedDocument,
        [Parameter(Mandatory = $true)][string]$ProjectPath,
        [Parameter(Mandatory = $true)][string]$WorkspaceRoot,
        [Parameter(Mandatory = $true)][string]$Platform,
        [Parameter(Mandatory = $true)][string]$Config,
        [Parameter(Mandatory = $true)][object]$ToolchainEnvironment
    )

    $projectDirectory = Split-Path -Parent $ProjectPath
    $propertyDocument = if ($null -ne $EvaluatedDocument) {
        $EvaluatedDocument
    }
    else {
        $Document
    }

    $physical = New-Object System.Collections.Generic.List[string]

    # Workspace inteiro: importante para quoted includes entre Units/pastas.
    Add-BuilderBridgeUniqueString `
        -List $physical `
        -Value $WorkspaceRoot

    # Diretórios dos próprios arquivos registrados.
    foreach ($item in @(
        Get-ProjectInfoItems `
            -Document $Document `
            -ProjectDirectory $projectDirectory
    )) {
        if (
            -not [string]::IsNullOrWhiteSpace($item.physicalPath)
        ) {
            Add-BuilderBridgeUniqueString `
                -List $physical `
                -Value (Split-Path -Parent $item.physicalPath)
        }
    }

    foreach ($propertyName in @(
        "IncludePath",
        "BCC_IncludePath"
    )) {
        $raw = Get-BuilderBridgeAccumulatedProperty `
            -Document $propertyDocument `
            -PropertyName $propertyName `
            -ProjectDirectory $projectDirectory `
            -Platform $Platform `
            -Config $Config

        foreach ($item in @(
            Split-BuilderBridgePathList -Value $raw
        )) {
            $resolved = Resolve-BuilderBridgeIncludeDirectory `
                -Value $item `
                -ProjectDirectory $projectDirectory

            if (
                -not [string]::IsNullOrWhiteSpace($resolved)
            ) {
                Add-BuilderBridgeUniqueString `
                    -List $physical `
                    -Value $resolved
            }
        }
    }

    # INCLUDE herdado do rsvars/MS toolchain. Nem todas as versões do
    # rsvars.bat expõem essa variável; sob StrictMode, acessar uma propriedade
    # inexistente em PSCustomObject gera erro. Por isso a leitura é tolerante.
    $toolchainInclude = Get-BuilderBridgeObjectPropertyString `
        -Object $ToolchainEnvironment `
        -Name "INCLUDE"

    foreach ($item in @(
        Split-BuilderBridgePathList `
            -Value $toolchainInclude
    )) {
        $resolved = Resolve-BuilderBridgeIncludeDirectory `
            -Value $item `
            -ProjectDirectory $projectDirectory

        if (-not [string]::IsNullOrWhiteSpace($resolved)) {
            Add-BuilderBridgeUniqueString `
                -List $physical `
                -Value $resolved
        }
    }

    foreach ($radPath in @(
        Get-BuilderBridgeStandardRadIncludeDirectories `
            -Platform $Platform `
            -Config $Config `
            -ToolchainEnvironment $ToolchainEnvironment
    )) {
        Add-BuilderBridgeUniqueString `
            -List $physical `
            -Value $radPath
    }

    foreach ($dependencyPath in @(
        Get-BuilderBridgeDependencyDirectories `
            -Document $propertyDocument `
            -ProjectDirectory $projectDirectory `
            -Platform $Platform `
            -Config $Config
    )) {
        Add-BuilderBridgeUniqueString `
            -List $physical `
            -Value $dependencyPath
    }

    $jsonPaths = New-Object System.Collections.Generic.List[string]

    foreach ($path in $physical.ToArray()) {
        $serialized = ConvertTo-BuilderBridgeCppVariablePath `
            -Path $path `
            -WorkspaceRoot $WorkspaceRoot `
            -ToolchainEnvironment $ToolchainEnvironment

        Add-BuilderBridgeUniqueString `
            -List $jsonPaths `
            -Value $serialized

        $isWorkspace = Test-BuilderBridgePathInside `
            -Candidate $path `
            -Root $WorkspaceRoot

        $isBds = (
            Test-BuilderBridgePathInside `
                -Candidate $path `
                -Root (Get-BuilderBridgeObjectPropertyString -Object $ToolchainEnvironment -Name "BDS")
        )

        # Componentes/SDKs externos:
        # o cpptools não procura subpastas de includePath por padrão.
        # "/**" força a busca recursiva e resolve boa parte dos headers de
        # componentes que usam #include "OutroHeader.hpp".
        if (-not $isBds -and -not $isWorkspace) {
            if ($serialized.EndsWith("/**")) {
                continue
            }

            Add-BuilderBridgeUniqueString `
                -List $jsonPaths `
                -Value ($serialized.TrimEnd("/") + "/**")
        }
    }

    # Garante a raiz do workspace recursiva no começo.
    $ordered = New-Object System.Collections.Generic.List[string]
    Add-BuilderBridgeUniqueString `
        -List $ordered `
        -Value '${workspaceFolder}/**'

    foreach ($path in $jsonPaths.ToArray()) {
        Add-BuilderBridgeUniqueString `
            -List $ordered `
            -Value $path
    }

    return $ordered.ToArray()
}

function Get-BuilderBridgeTargetDefines {
    param(
        [Parameter(Mandatory = $true)][System.Xml.XmlDocument]$Document,
        [System.Xml.XmlDocument]$EvaluatedDocument,
        [Parameter(Mandatory = $true)][string]$ProjectPath,
        [Parameter(Mandatory = $true)][string]$Platform,
        [Parameter(Mandatory = $true)][string]$Config
    )

    $projectDirectory = Split-Path -Parent $ProjectPath
    $propertyDocument = if ($null -ne $EvaluatedDocument) {
        $EvaluatedDocument
    }
    else {
        $Document
    }
    $result = New-Object System.Collections.Generic.List[string]

    $raw = Get-BuilderBridgeAccumulatedProperty `
        -Document $propertyDocument `
        -PropertyName "BCC_Define" `
        -ProjectDirectory $projectDirectory `
        -Platform $Platform `
        -Config $Config

    foreach ($define in @(
        Split-BuilderBridgePathList -Value $raw
    )) {
        Add-BuilderBridgeUniqueString `
            -List $result `
            -Value $define
    }

    Add-BuilderBridgeUniqueString -List $result -Value "BUILDER_BRIDGE_INTELLISENSE=1"
    Add-BuilderBridgeUniqueString -List $result -Value "_WIN32"

    if ($Platform -imatch '^Win64') {
        Add-BuilderBridgeUniqueString -List $result -Value "_WIN64"
    }

    # RAD Studio moderno usa Unicode para VCL/FMX.
    Add-BuilderBridgeUniqueString -List $result -Value "UNICODE"
    Add-BuilderBridgeUniqueString -List $result -Value "_UNICODE"

    $target = Get-ProjectInfoTarget `
        -Document $Document `
        -ProjectPath $ProjectPath `
        -Platform $Platform `
        -Config $Config `
        -ActivePlatform $Platform `
        -ActiveConfig $Config

    if ($target.debug.debuggable) {
        Add-BuilderBridgeUniqueString -List $result -Value "_DEBUG"
        Add-BuilderBridgeUniqueString -List $result -Value "DEBUG"
    }
    else {
        Add-BuilderBridgeUniqueString -List $result -Value "NDEBUG"
    }

    return $result.ToArray()
}

function Get-BuilderBridgeCompilerIntelliSenseData {
    param(
        [Parameter(Mandatory = $true)][object]$Compiler,
        [Parameter(Mandatory = $true)][string]$Platform
    )

    $is64 = $Platform -imatch '^Win64'
    $arch = if ($is64) { "x64" } else { "x86" }

    $compilerPath = ""
    $compilerArgs = New-Object System.Collections.Generic.List[string]
    $mode = "windows-msvc-$arch"

    if (-not [string]::IsNullOrWhiteSpace($Compiler.executable)) {
        $command = Get-Command `
            $Compiler.executable `
            -ErrorAction SilentlyContinue

        if ($null -ne $command) {
            $compilerPath = ConvertTo-ForwardSlashPath `
                -Path $command.Source
        }
    }

    if (
        $Compiler.name -in @(
            "BCC32C",
            "BCC64",
            "BCC64X"
        )
    ) {
        $mode = "windows-clang-$arch"

        # O Clang possui suporte documentado às Borland extensions.
        # O argumento também deixa explícito ao compiler query do cpptools
        # qual dialeto estamos tentando representar.
        $compilerArgs.Add("-fborland-extensions")
    }
    elseif ($Compiler.name -eq "BCC32") {
        # BCC32 clássico não é um driver Clang e pode não compreender o
        # protocolo de compiler query do cpptools.
        $compilerPath = ""
        $mode = "windows-msvc-x86"
    }

    return [PSCustomObject]@{
        compilerPath = $compilerPath
        intelliSenseMode = $mode
        compilerArgs = $compilerArgs.ToArray()
    }
}

function Get-BuilderBridgeCompatibilityHeader {
    return @'
#ifndef BUILDER_BRIDGE_BR_EMBARCADERO_COMPAT_H
#define BUILDER_BRIDGE_BR_EMBARCADERO_COMPAT_H

/*
 * Builder Bridge BR - Embarcadero C++Builder IntelliSense compatibility shim
 *
 * GENERATED FILE.
 *
 * IMPORTANT:
 *   This header exists ONLY for an external editor/parser such as the
 *   Microsoft C/C++ IntelliSense engine in Visual Studio Code.
 *
 *   It MUST NOT be manually included by the real C++Builder project and it
 *   MUST NOT be passed to BCC32/BCC32C/BCC64/BCC64X by rad-tools.
 *
 * The real compiler semantics remain those implemented by Embarcadero.
 * The macros below are parser approximations only; they do not reproduce
 * Delphi RTTI, properties, closures, packages or calling conventions.
 */

#if defined(BUILDER_BRIDGE_INTELLISENSE)

/*
 * Compiler identity.
 *
 * A number of C++Builder headers and user projects gate interoperability
 * declarations with these macros. Values are intentionally conservative;
 * they are markers for IntelliSense, not a compiler-version promise.
 */
#ifndef __CODEGEARC__
#  define __CODEGEARC__ 1
#endif

#ifndef __BORLANDC__
#  define __BORLANDC__ 1
#endif

#ifndef __BCPLUSPLUS__
#  define __BCPLUSPLUS__ 1
#endif

/*
 * C++Builder visibility sections.
 */
#ifndef __published
#  define __published public
#endif

#ifndef __automated
#  define __automated public
#endif

/*
 * Delphi/C++Builder method extensions.
 */
#ifndef __closure
#  define __closure
#endif

#ifndef __classmethod
#  define __classmethod
#endif

#ifndef __msfastcall
#  define __msfastcall
#endif

#ifndef __msreturn
#  define __msreturn
#endif

#ifndef __thread
#  define __thread thread_local
#endif

#ifndef __pascal
#  define __pascal
#endif

#ifndef _pascal
#  define _pascal
#endif

#ifndef pascal
#  define pascal
#endif

/*
 * C++Builder operators/directives.
 *
 * __classid and __delphirtti return metadata in the real compiler. nullptr
 * is intentionally used as a parser-only placeholder.
 */
#ifndef __classid
#  define __classid(type) nullptr
#endif

#ifndef __delphirtti
#  define __delphirtti(type) nullptr
#endif

#ifndef __dispid
#  define __dispid(value)
#endif

#ifndef __rtti
#  define __rtti
#endif

#ifndef __emit__
#  define __emit__(...)
#endif

/*
 * The Microsoft parser understands __declspec itself, but several
 * C++Builder-only declspec attributes do not exist in MSVC:
 *
 *   delphiclass, delphirecord, delphireturn, delphirtti,
 *   dynamic, hidesbase, package, pascalimplementation.
 *
 * For IntelliSense we discard declspec semantics entirely. This also
 * neutralizes package import/export annotations. Actual compilation never
 * sees this shim.
 */
#ifdef __declspec
#  undef __declspec
#endif
#define __declspec(...)

/*
 * Common macros emitted by Delphi-generated HPP files / sysmac headers.
 */
#ifndef PACKAGE
#  define PACKAGE
#endif

#ifndef DELPHI_PACKAGE
#  define DELPHI_PACKAGE
#endif

#ifndef DELPHICLASS
#  define DELPHICLASS
#endif

#ifndef DELPHIRECORD
#  define DELPHIRECORD
#endif

#ifndef DELPHIRTTI
#  define DELPHIRTTI
#endif

#ifndef PASCALIMPLEMENTATION
#  define PASCALIMPLEMENTATION
#endif

#ifndef RTL_DELPHIRETURN
#  define RTL_DELPHIRETURN
#endif

#ifndef HIDESBASE
#  define HIDESBASE
#endif

#ifndef DYNAMIC
#  define DYNAMIC
#endif

#ifndef WIDECHAR_IS_WCHAR
#  define WIDECHAR_IS_WCHAR
#endif

/*
 * Delphi compatibility macro documented by Embarcadero.
 * MSVC has also used __interface as an extension, so only define it when the
 * parser did not already provide one.
 */
#ifndef __interface
#  define __interface struct
#endif

/*
 * Legacy import/export tokens.
 */
#ifndef __import
#  define __import
#endif

#ifndef _import
#  define _import
#endif

#ifndef __export
#  define __export
#endif

#ifndef _export
#  define _export
#endif

/*
 * Extended integer spellings. MSVC normally understands these already;
 * fallbacks are retained for alternative parsers.
 */
#ifndef __int8
#  define __int8 signed char
#endif

#ifndef __int16
#  define __int16 short
#endif

#ifndef __int32
#  define __int32 int
#endif

#ifndef __int64
#  define __int64 long long
#endif

/*
 * typeof family used by older C++Builder code.
 */
#ifndef typeof
#  define typeof(expr) decltype(expr)
#endif

#ifndef __typeof
#  define __typeof(expr) decltype(expr)
#endif

#ifndef __typeof__
#  define __typeof__(expr) decltype(expr)
#endif

/*
 * __property is the difficult extension.
 *
 * C++Builder property declarations use syntax such as:
 *
 *   __property int Value = { read=FValue, write=SetValue };
 *
 * There is no preprocessor-only transformation that can faithfully convert
 * the complete grammar into standard C++/MSVC property syntax because the
 * accessor block appears after the declarator.
 *
 * Removing the prefix lets IntelliSense recover far enough to understand the
 * surrounding class in most HPP/VCL headers. Individual property declarations
 * can still produce a parser diagnostic depending on cpptools version.
 *
 * Full semantic behavior remains available only to a parser/compiler with
 * Borland extensions (for example Clang with -fborland-extensions or the
 * actual C++Builder compiler).
 */
#ifndef __property
#  define __property
#endif

#endif /* BUILDER_BRIDGE_INTELLISENSE */

#endif /* BUILDER_BRIDGE_BR_EMBARCADERO_COMPAT_H */
'@
}

function Get-BuilderBridgeForcedIncludes {
    param(
        [Parameter(Mandatory = $true)][string]$WorkspaceRoot,
        [Parameter(Mandatory = $true)][object]$ToolchainEnvironment
    )

    $result = New-Object System.Collections.Generic.List[string]
    $bdsInclude = Get-BuilderBridgeObjectPropertyString `
        -Object $ToolchainEnvironment `
        -Name "BDSINCLUDE"

    if (-not [string]::IsNullOrWhiteSpace($bdsInclude)) {
        $defs = Join-Path $bdsInclude "windows\crtl\_defs.h"

        if (Test-Path -LiteralPath $defs -PathType Leaf) {
            Add-BuilderBridgeUniqueString `
                -List $result `
                -Value '${BDSINCLUDE}/windows/crtl/_defs.h'
        }
    }

    Add-BuilderBridgeUniqueString `
        -List $result `
        -Value '${workspaceFolder}/.vscode/embarcadero_compat.h'

    if (-not [string]::IsNullOrWhiteSpace($bdsInclude)) {
        $systemHpp = Join-Path $bdsInclude "windows\rtl\System.hpp"

        if (Test-Path -LiteralPath $systemHpp -PathType Leaf) {
            Add-BuilderBridgeUniqueString `
                -List $result `
                -Value '${BDSINCLUDE}/windows/rtl/System.hpp'
        }
    }

    return $result.ToArray()
}

function Get-BuilderBridgeCppPropertiesObject {
    param(
        [Parameter(Mandatory = $true)][System.Xml.XmlDocument]$Document,
        [Parameter(Mandatory = $true)][string]$ProjectPath,
        [Parameter(Mandatory = $true)][string]$WorkspaceRoot,
        [Parameter(Mandatory = $true)][object]$ToolchainEnvironment
    )

    $matrix = @(Get-PlatformConfigMatrix -Document $Document)

    if ($matrix.Count -eq 0) {
        Throw-RadError "Não foi possível obter a matriz Platform/Config para gerar c_cpp_properties.json."
    }

    $activePlatform = Resolve-Platform `
        -Document $Document `
        -RequestedPlatform $null

    $activeConfig = Resolve-BuildConfiguration `
        -Document $Document `
        -RequestedConfig $null `
        -Platform $activePlatform

    $orderedMatrix = @(
        $matrix |
            Sort-Object `
                @{ Expression = {
                    if (
                        $_.Platform -ieq $activePlatform -and
                        $_.Config -ieq $activeConfig
                    ) {
                        0
                    }
                    else {
                        1
                    }
                } },
                Platform,
                Config
    )

    $configurations = New-Object System.Collections.Generic.List[object]

    foreach ($entry in $orderedMatrix) {
        $platform = [string]$entry.Platform
        $config = [string]$entry.Config

        $evaluatedDocument = Get-BuilderBridgePreprocessedProjectDocument `
            -Document $Document `
            -ProjectPath $ProjectPath `
            -Platform $platform `
            -Config $config

        $compiler = Get-ProjectInfoCompiler `
            -Document $Document `
            -Platform $platform `
            -Config $config

        $compilerData = Get-BuilderBridgeCompilerIntelliSenseData `
            -Compiler $compiler `
            -Platform $platform

        $includePath = @(
            Get-BuilderBridgeTargetIncludes `
                -Document $Document `
                -EvaluatedDocument $evaluatedDocument `
                -ProjectPath $ProjectPath `
                -WorkspaceRoot $WorkspaceRoot `
                -Platform $platform `
                -Config $config `
                -ToolchainEnvironment $ToolchainEnvironment
        )

        $defines = @(
            Get-BuilderBridgeTargetDefines `
                -Document $Document `
                -EvaluatedDocument $evaluatedDocument `
                -ProjectPath $ProjectPath `
                -Platform $platform `
                -Config $config
        )

        $forcedInclude = @(
            Get-BuilderBridgeForcedIncludes `
                -WorkspaceRoot $WorkspaceRoot `
                -ToolchainEnvironment $ToolchainEnvironment
        )

        $browsePath = New-Object System.Collections.Generic.List[string]

        foreach ($path in $includePath) {
            $browse = $path

            if ($browse.EndsWith("/**")) {
                $browse = $browse.Substring(0, $browse.Length - 3)
            }

            Add-BuilderBridgeUniqueString `
                -List $browsePath `
                -Value $browse
        }

        $isActive = (
            $platform -ieq $activePlatform -and
            $config -ieq $activeConfig
        )

        $displayName = "BuilderBridge $platform - $config"

        if ($isActive) {
            $displayName += " *"
        }

        $configuration = [ordered]@{
            name = $displayName
            includePath = $includePath
            forcedInclude = $forcedInclude
            defines = $defines
            compilerPath = $compilerData.compilerPath
            compilerArgs = @($compilerData.compilerArgs)
            # Literal esperado pelo c_cpp_properties.json. Aspas simples impedem o PowerShell
            # de tentar expandir ${default} sob Set-StrictMode.
            cStandard = '${default}'
            cppStandard = '${default}'
            intelliSenseMode = $compilerData.intelliSenseMode
            recursiveIncludes = [ordered]@{
                priority = "beforeSystemIncludes"
                order = "depthFirst"
                reduce = "always"
            }
            mergeConfigurations = $true
            browse = [ordered]@{
                path = $browsePath.ToArray()
                limitSymbolsToIncludedHeaders = $true
            }
        }

        $configurations.Add([PSCustomObject]$configuration)
    }

    $envBlock = [ordered]@{}

    foreach ($name in @(
        "BDS",
        "BDSBIN",
        "BDSINCLUDE",
        "BDSLIB",
        "BDSCOMMONDIR",
        "BDSPLATFORMSDKSDIR",
        "FrameworkDir",
        "FrameworkVersion",
        "WindowsSdkDir",
        "UniversalCRTSdkDir",
        "UCRTVersion"
    )) {
        $property = $ToolchainEnvironment.PSObject.Properties[$name]

        if (
            $null -eq $property -or
            [string]::IsNullOrWhiteSpace([string]$property.Value)
        ) {
            continue
        }

        $envBlock[$name] = ConvertTo-ForwardSlashPath `
            -Path ([string]$property.Value)
    }

    return [PSCustomObject][ordered]@{
        env = [PSCustomObject]$envBlock
        configurations = $configurations.ToArray()
        version = 4
        enableConfigurationSquiggles = $true
    }
}

function Invoke-GenerateCppProperties {
    param(
        [Parameter(Mandatory = $true)][System.Xml.XmlDocument]$Document,
        [Parameter(Mandatory = $true)][string]$ProjectPath
    )

    $installation = Resolve-RadStudioInstallation -Required
    $rsvars = $installation.RsVars

    Import-RadEnvironment -RsVarsPath $rsvars

    $toolchainEnvironment = Get-RadToolchainEnvironmentSnapshot

    $bdsInclude = Get-BuilderBridgeObjectPropertyString `
        -Object $toolchainEnvironment `
        -Name "BDSINCLUDE"

    if ([string]::IsNullOrWhiteSpace($bdsInclude)) {
        Throw-RadError @"
rsvars.bat foi carregado, porém BDSINCLUDE não ficou disponível.

Instalação:
  $($installation.RootDir)

Não é seguro gerar o IntelliSense sem conhecer o include root real do RAD.
"@
    }

    $workspaceRoot = Get-BuilderBridgeWorkspaceRoot `
        -ProjectPath $ProjectPath

    $vscodeDirectory = Join-Path $workspaceRoot ".vscode"
    $cppPropertiesPath = Join-Path `
        $vscodeDirectory `
        "c_cpp_properties.json"

    $compatPath = Join-Path `
        $vscodeDirectory `
        "embarcadero_compat.h"

    New-Item `
        -ItemType Directory `
        -Path $vscodeDirectory `
        -Force |
        Out-Null

    [void](Backup-BuilderBridgeGeneratedFile -Path $cppPropertiesPath)
    [void](Backup-BuilderBridgeGeneratedFile -Path $compatPath)

    $compat = Get-BuilderBridgeCompatibilityHeader

    Write-BuilderBridgeUtf8File `
        -Path $compatPath `
        -Content $compat

    $cppProperties = Get-BuilderBridgeCppPropertiesObject `
        -Document $Document `
        -ProjectPath $ProjectPath `
        -WorkspaceRoot $workspaceRoot `
        -ToolchainEnvironment $toolchainEnvironment

    $json = $cppProperties |
        ConvertTo-Json -Depth 20

    Write-BuilderBridgeUtf8File `
        -Path $cppPropertiesPath `
        -Content ($json + [Environment]::NewLine)

    Write-RadOk "IntelliSense do Builder Bridge BR gerado a partir da árvore de dependências do projeto."
    Write-RadInfo "Workspace  : $workspaceRoot"
    Write-RadInfo "RAD/BDS    : $($installation.RootDir)"
    Write-RadInfo "BDSINCLUDE : $bdsInclude"
    Write-RadInfo "CPP config : $cppPropertiesPath"
    Write-RadInfo "Compat H   : $compatPath"
    Write-RadInfo "Análise     : cbproj + imports MSBuild (/pp) + paths de include/search/lib"
    Write-RadInfo (
        "Configs    : {0} Platform/Config(s)" -f `
        $cppProperties.configurations.Count
    )

    return [PSCustomObject]@{
        workspaceRoot = $workspaceRoot
        project = $ProjectPath
        radStudio = $installation.RootDir
        rsVars = $rsvars
        bdsInclude = $bdsInclude
        cppProperties = $cppPropertiesPath
        compatibilityHeader = $compatPath
        configurations = $cppProperties.configurations.Count
    }
}


$script:ExecutionTimer = [System.Diagnostics.Stopwatch]::StartNew()

# Pré-detecção para que até erros de parsing de uma chamada --json
# possam retornar JSON sem mensagens humanas misturadas no stdout.
$script:JsonOutputRequested = @(
    $args |
        Where-Object {
            ([string]$_).ToLowerInvariant() -eq "--json" -or
            ([string]$_).ToLowerInvariant() -eq "/json"
        }
).Count -gt 0

$script:SuppressHumanOutput = $script:JsonOutputRequested

try {
    $options = Parse-CommandLine -Arguments $args
    $script:JsonOutputRequested = [bool]$options.Json
    $script:SuppressHumanOutput = $script:JsonOutputRequested

    if ($options.Json -and -not ($options.ProjectInfo -or $options.RadVersions)) {
        Throw-RadError "--json atualmente só pode ser usado com --project-info ou --rad-versions."
    }

    if ($options.ProjectInfo -and $options.RadVersions) {
        Throw-RadError "--project-info e --rad-versions são operações independentes e não podem ser combinadas."
    }

    if ($options.LicenseRequested) {
        Show-License -Language $options.LicenseLanguage
        return
    }

    if (-not $options.HadAnyArgument -or $options.Help) {
        Show-Help
        return
    }

    # Precedência de ambiente:
    #
    # Windows/User/System
    #        ↓
    # ambiente já herdado da sessão VS Code
    #        ↓
    # .env localizado no workspace/groupproj
    #
    # CLI explícita (--project, --platform, --config etc.) continua sendo
    # a autoridade máxima para a execução atual.
    $dotEnvInfo = Import-RadDotEnv `
        -ExplicitProject $options.Project `
        -Quiet:($options.Json -or $options.RadVersions)

    if ($options.RadVersions) {
        if (
            $null -ne $options.Action -or
            $options.AddCodeFiles.Count -gt 0 -or
            $options.GenerateDelphiHppFiles.Count -gt 0 -or
            $options.RemoveCodeFiles.Count -gt 0 -or
            $options.RemoveCodeFromBuildFiles.Count -gt 0 -or
            $options.ShowDependencies -or
            $options.GenerateCppProperties -or
            -not [string]::IsNullOrWhiteSpace($options.NewItemKind) -or
            -not [string]::IsNullOrWhiteSpace($options.NewVirtualFolder) -or
            $options.MoveProjectItems.Count -gt 0 -or
            $options.MoveVirtualFolders.Count -gt 0 -or
            $options.TargetSpecified -or
            $options.SetTargetSpecified -or
            $options.PlatformSpecified -or
            $options.ConfigSpecified
        ) {
            Throw-RadError "--rad-versions é uma operação independente; use apenas --rad-versions [--json]."
        }

        $radVersionsInfo = Get-RadVersionsInfo

        if ($options.Json) {
            $radVersionsInfo | ConvertTo-Json -Depth 20 | Write-Output
        }
        else {
            Show-RadVersionsHuman -Info $radVersionsInfo
        }

        return
    }

    if (
        $null -eq $options.Action -and
        $options.AddCodeFiles.Count -eq 0 -and
        $options.GenerateDelphiHppFiles.Count -eq 0 -and
        $options.RemoveCodeFiles.Count -eq 0 -and
        $options.RemoveCodeFromBuildFiles.Count -eq 0 -and
        -not $options.ShowDependencies -and
        -not $options.ProjectInfo -and
        -not $options.RadVersions -and
        -not $options.GenerateCppProperties -and
        [string]::IsNullOrWhiteSpace($options.NewItemKind) -and
        [string]::IsNullOrWhiteSpace($options.NewVirtualFolder) -and
        $options.MoveProjectItems.Count -eq 0 -and
        $options.MoveVirtualFolders.Count -eq 0 -and
        -not $options.TargetSpecified -and
        -not $options.SetTargetSpecified -and
        -not $options.PlatformSpecified -and
        -not $options.ConfigSpecified
    ) {
        Show-Help
        return
    }

    $projectPath = Resolve-ProjectPath -ExplicitProject $options.Project
    $projectDirectory = Split-Path -Parent $projectPath
    $document = Load-ProjectXml -ProjectPath $projectPath

    $selectedPlatformBefore = Resolve-Platform -Document $document -RequestedPlatform $null
    $selectedConfigBefore = Resolve-BuildConfiguration `
        -Document $document `
        -RequestedConfig $null `
        -Platform $selectedPlatformBefore

    if ($options.GenerateCppProperties) {
        if ($null -ne $options.Action) {
            Throw-RadError "--generate-cpp-properties é uma operação independente; não combine com Make/Build/Clean/CodeFile."
        }

        if (
            $options.PlatformSpecified -or
            $options.ConfigSpecified -or
            $options.TargetSpecified -or
            $options.SetTargetSpecified
        ) {
            Throw-RadError @"
--generate-cpp-properties gera uma configuração para TODA a matriz Platform x Config.

Não combine com --platform/--config/--target/--set-target.
"@
        }

        if (
            $options.AddCodeFiles.Count -gt 0 -or
            $options.RemoveCodeFiles.Count -gt 0 -or
            $options.RemoveCodeFromBuildFiles.Count -gt 0 -or
            $options.GenerateDelphiHppFiles.Count -gt 0 -or
            -not [string]::IsNullOrWhiteSpace($options.NewItemKind) -or
            -not [string]::IsNullOrWhiteSpace($options.NewVirtualFolder) -or
            $options.MoveProjectItems.Count -gt 0 -or
            $options.MoveVirtualFolders.Count -gt 0
        ) {
            Throw-RadError "--generate-cpp-properties não deve ser combinado com operações que alteram itens do cbproj."
        }

        [void](Invoke-GenerateCppProperties `
            -Document $document `
            -ProjectPath $projectPath)

        return
    }

    if ($options.ProjectInfo) {
        if (
            $options.PlatformSpecified -or
            $options.ConfigSpecified -or
            $options.TargetSpecified -or
            $options.SetTargetSpecified
        ) {
            Throw-RadError "--project-info já retorna toda a matriz Platform/Config; não combine com --platform/--config/--target/--set-target."
        }

        $info = Get-ProjectInfo `
            -Document $document `
            -ProjectPath $projectPath `
            -DotEnvInfo $dotEnvInfo

        if ($options.Json) {
            $info | ConvertTo-Json -Depth 20 | Write-Output
        }
        else {
            Show-ProjectInfoHuman -Info $info
        }

        return
    }

    if ($options.TargetSpecified -and $options.SetTargetSpecified) {
        Throw-RadError "--target e --set-target são mutuamente exclusivos."
    }

    if (
        ($options.TargetSpecified -or $options.SetTargetSpecified) -and
        ($options.PlatformSpecified -or $options.ConfigSpecified)
    ) {
        Throw-RadError "Não combine --target/--set-target com --platform/--config."
    }

    $hasMoveRequest = (
        $options.MoveProjectItems.Count -gt 0 -or
        $options.MoveVirtualFolders.Count -gt 0
    )

    if ($hasMoveRequest) {
        if (
            [string]::IsNullOrWhiteSpace($options.MoveDestinationVirtualFolder) -and
            -not $options.MoveDestinationProjectRoot
        ) {
            Throw-RadError "Movimentação virtual exige --to-virtual-folder <pasta|GUID> ou --to-project-root."
        }

        if (
            -not [string]::IsNullOrWhiteSpace($options.MoveDestinationVirtualFolder) -and
            $options.MoveDestinationProjectRoot
        ) {
            Throw-RadError "--to-virtual-folder e --to-project-root são mutuamente exclusivos."
        }

        if (
            $null -ne $options.Action -or
            $options.AddCodeFiles.Count -gt 0 -or
            $options.GenerateDelphiHppFiles.Count -gt 0 -or
            $options.RemoveCodeFiles.Count -gt 0 -or
            $options.RemoveCodeFromBuildFiles.Count -gt 0 -or
            -not [string]::IsNullOrWhiteSpace($options.NewItemKind) -or
            -not [string]::IsNullOrWhiteSpace($options.NewVirtualFolder) -or
            $options.ShowDependencies -or
            $options.PlatformSpecified -or
            $options.ConfigSpecified -or
            $options.TargetSpecified -or
            $options.SetTargetSpecified
        ) {
            Throw-RadError "Movimentação virtual é uma operação independente; não combine com build, criação/remoção de itens, targets ou consultas."
        }
    }
    elseif (
        -not [string]::IsNullOrWhiteSpace($options.MoveDestinationVirtualFolder) -or
        $options.MoveDestinationProjectRoot
    ) {
        Throw-RadError "Destino virtual informado sem --move-project-item/--move-virtual-folder."
    }

    if ($options.SetTargetSpecified) {
        if (
            $null -ne $options.Action -or
            $options.AddCodeFiles.Count -gt 0 -or
            $options.GenerateDelphiHppFiles.Count -gt 0 -or
            $options.RemoveCodeFiles.Count -gt 0 -or
            $options.RemoveCodeFromBuildFiles.Count -gt 0 -or
            -not [string]::IsNullOrWhiteSpace($options.NewItemKind) -or
            -not [string]::IsNullOrWhiteSpace($options.NewVirtualFolder) -or
            $options.MoveProjectItems.Count -gt 0 -or
            $options.MoveVirtualFolders.Count -gt 0 -or
            $options.ShowDependencies
        ) {
            Throw-RadError "--set-target é uma operação independente. Use-a apenas para definir o target padrão do cbproj."
        }
    }

    # -----------------------------------------------------------------
    # Queries de Platform/Config
    # -----------------------------------------------------------------
    $hasHumanQuery = (
        $options.PlatformQuery -or
        $options.ConfigQuery -or
        $options.PlatformCurrentQuery -or
        $options.ConfigCurrentQuery
    )

    if (
        $hasHumanQuery -and
        $null -ne $options.Action
    ) {
        Throw-RadError "Consulta de Platform/Config sem valor não pode ser combinada com --make, --build, --clean ou --code-file."
    }

    if ($options.ConfigQuery -and -not $options.PlatformSpecified) {
        Throw-RadError @"
--config sem valor precisa de uma Platform para saber quais configurações listar.

Use:
  --platform Win64 --config
ou:
  --platform --config
"@
    }

    if ($options.PlatformQuery -and $options.ConfigQuery) {
        Show-PlatformConfigTable -Document $document
        return
    }

    if ($options.ConfigQuery) {
        if ([string]::IsNullOrWhiteSpace($options.Platform)) {
            # --platform --config já foi tratado acima.
            Throw-RadError "--config sem valor exige --platform <nome> ou --platform."
        }

        Show-PlatformConfigTable `
            -Document $document `
            -Platform $options.Platform

        return
    }

    if ($options.PlatformQuery) {
        Show-PlatformsTable -Document $document
        return
    }

    if ($options.PlatformCurrentQuery -and $options.ConfigCurrentQuery) {
        Write-Output ([PSCustomObject]@{
            Platform = $selectedPlatformBefore
            Config = $selectedConfigBefore
        } | Format-Table -AutoSize | Out-String).TrimEnd()
        return
    }

    if ($options.PlatformCurrentQuery) {
        Write-Output $selectedPlatformBefore
        return
    }

    if ($options.ConfigCurrentQuery) {
        Write-Output $selectedConfigBefore
        return
    }

    # -----------------------------------------------------------------
    # Escrita da seleção ativa no cbproj.
    #
    # Regras:
    #   --platform Win64
    #       => altera Platform, não Config.
    #
    #   --config Debug
    #       => altera Config, não Platform.
    #
    #   --platform Win64 --config Release
    #       => NÃO altera Platform; usa Win64 apenas para validar/escopar
    #          Release e altera somente Config.
    # -----------------------------------------------------------------
    $projectModified = $false

    $hasPlatformValue = (
        $options.PlatformSpecified -and
        -not [string]::IsNullOrWhiteSpace($options.Platform)
    )

    $hasConfigValue = (
        $options.ConfigSpecified -and
        -not [string]::IsNullOrWhiteSpace($options.Config)
    )

    $runtimePlatform = $selectedPlatformBefore
    $runtimeConfig = $selectedConfigBefore

    if ($options.TargetSpecified) {
        $runtimePlatform = Resolve-Platform `
            -Document $document `
            -RequestedPlatform $options.TargetPlatform

        $runtimeConfig = Resolve-BuildConfiguration `
            -Document $document `
            -RequestedConfig $options.TargetConfig `
            -Platform $runtimePlatform

        Write-RadInfo "Target temporário: $runtimePlatform / $runtimeConfig"
    }
    elseif ($options.SetTargetSpecified) {
        $runtimePlatform = Resolve-Platform `
            -Document $document `
            -RequestedPlatform $options.SetTargetPlatform

        $runtimeConfig = Resolve-BuildConfiguration `
            -Document $document `
            -RequestedConfig $options.SetTargetConfig `
            -Platform $runtimePlatform

        if (Set-SelectedProjectPlatform -Document $document -Platform $runtimePlatform) {
            $projectModified = $true
        }

        if (
            Set-SelectedProjectConfig `
                -Document $document `
                -Config $runtimeConfig `
                -ValidationPlatform $runtimePlatform
        ) {
            $projectModified = $true
        }

        Write-RadOk "Target padrão alterado para: $runtimePlatform / $runtimeConfig"
    }
    else {
        if ($hasPlatformValue) {
            $runtimePlatform = Resolve-Platform `
                -Document $document `
                -RequestedPlatform $options.Platform
        }

        if ($hasConfigValue) {
            $runtimeConfig = Resolve-BuildConfiguration `
                -Document $document `
                -RequestedConfig $options.Config `
                -Platform $runtimePlatform
        }

        if ($hasPlatformValue -and -not $hasConfigValue) {
            if (Set-SelectedProjectPlatform -Document $document -Platform $runtimePlatform) {
                $projectModified = $true
                Write-RadOk "Platform ativa alterada para: $runtimePlatform"
            }

            # A Config permanece a que já estava ativa.
            $runtimeConfig = Resolve-BuildConfiguration `
                -Document $document `
                -RequestedConfig $selectedConfigBefore `
                -Platform $runtimePlatform
        }
        elseif ($hasConfigValue) {
            # Mesmo com --platform <X>, somente Config é persistida quando ambos
            # foram informados, mantendo compatibilidade com a CLI histórica.
            if (
                Set-SelectedProjectConfig `
                    -Document $document `
                    -Config $runtimeConfig `
                    -ValidationPlatform $runtimePlatform
            ) {
                $projectModified = $true
                Write-RadOk "Config ativa alterada para: $runtimeConfig"
            }
        }
    }

    Write-RadInfo "Projeto   : $projectPath"
    Write-RadInfo "Raíz      : $projectDirectory"
    Write-RadInfo "Config    : $runtimeConfig"
    Write-RadInfo "Platform  : $runtimePlatform"

    if (
        -not $options.TargetSpecified -and
        -not $options.SetTargetSpecified -and
        $hasPlatformValue -and
        $hasConfigValue -and
        $runtimePlatform -ine $selectedPlatformBefore
    ) {
        Write-RadInfo "Platform RAD preservada: $selectedPlatformBefore"
    }

    $moveChanged = $false

    if ($hasMoveRequest) {
        $destinationFolder = $null

        if (-not $options.MoveDestinationProjectRoot) {
            $destinationFolder = Get-CbprojVirtualFolderByReference `
                -Document $document `
                -Reference $options.MoveDestinationVirtualFolder

            if ($null -eq $destinationFolder) {
                Throw-RadError "Pasta virtual de destino não encontrada: $($options.MoveDestinationVirtualFolder)"
            }
        }

        # Pastas primeiro. Como os itens referenciam VFOLDER por GUID, mover uma
        # pasta preserva automaticamente a associação de todo o seu conteúdo.
        foreach ($virtualFolder in $options.MoveVirtualFolders) {
            Move-CbprojVirtualFolder `
                -Document $document `
                -SourceReference ([string]$virtualFolder) `
                -DestinationFolder $destinationFolder `
                -Modified ([ref]$projectModified)
        }

        foreach ($projectItem in $options.MoveProjectItems) {
            Move-ProjectCodeItemVirtualFolder `
                -Document $document `
                -ProjectPath $projectPath `
                -CodeFileArgument ([string]$projectItem) `
                -DestinationFolder $destinationFolder `
                -Modified ([ref]$projectModified)
        }

        $moveChanged = $projectModified
    }

    $newItemPaths = @()
    $newDelphiPascalPath = $null

    if (-not [string]::IsNullOrWhiteSpace($options.NewVirtualFolder)) {
        $createdVirtualFolder = Ensure-CbprojVirtualFolderPath `
            -Document $document `
            -VirtualFolderPath $options.NewVirtualFolder `
            -Modified ([ref]$projectModified)

        [void](Ensure-NewVirtualFolderPhysicalDirectory `
            -ProjectPath $projectPath `
            -VirtualFolderPath $createdVirtualFolder.Path)

        Write-RadOk "Pasta virtual disponível: $($createdVirtualFolder.Path)"
    }

    if (-not [string]::IsNullOrWhiteSpace($options.NewItemKind)) {
        $newItemPaths = @(
            New-BuilderBridgeProjectItem `
                -Document $document `
                -ProjectPath $projectPath `
                -Kind $options.NewItemKind `
                -Name $options.NewItemName `
                -RequestedDirectory $options.NewItemDirectory `
                -VirtualFolderPath $options.NewItemVirtualFolder `
                -Modified ([ref]$projectModified)
        )

        if ($options.NewItemKind -eq "DelphiUnit" -and $newItemPaths.Count -gt 0) {
            $newDelphiPascalPath = $newItemPaths[0]
        }
    }

    $addingDelphiPascal = (
        @(
            $options.AddCodeFiles |
                Where-Object {
                    [System.IO.Path]::GetExtension([string]$_) -ieq ".pas"
                }
        ).Count -gt 0 -or
        $options.NewItemKind -eq "DelphiUnit"
    )

    $requiresToolchain = (
        $options.Action -in @("Make", "Build", "CodeFile") -or
        $options.GenerateDelphiHppFiles.Count -gt 0 -or
        $addingDelphiPascal
    )

    $rsvars = Initialize-RadToolchain -Required $requiresToolchain

    if ($null -ne $rsvars) {
        Show-ToolchainVersions `
            -RsVarsPath $rsvars `
            -Platform $runtimePlatform `
            -Document $document `
            -Config $runtimeConfig

        Assert-Win32CompilerAvailable `
            -Document $document `
            -Platform $runtimePlatform `
            -Config $runtimeConfig
    }

    foreach ($codeFile in $options.AddCodeFiles) {
        Add-CodeFileToProject `
            -Document $document `
            -ProjectPath $projectPath `
            -CodeFileArgument $codeFile `
            -Modified ([ref]$projectModified)
    }

    foreach ($codeFile in $options.RemoveCodeFromBuildFiles) {
        Remove-CodeFileFromBuild `
            -Document $document `
            -ProjectPath $projectPath `
            -CodeFileArgument $codeFile `
            -Modified ([ref]$projectModified)
    }

    foreach ($codeFile in $options.RemoveCodeFiles) {
        Remove-CodeFileFromProject `
            -Document $document `
            -ProjectPath $projectPath `
            -CodeFileArgument $codeFile `
            -Modified ([ref]$projectModified)
    }

    if ($projectModified) {
        Save-ProjectXmlWithBackup -Document $document -ProjectPath $projectPath

        # Recarrega o XML salvo para as operações seguintes.
        $document = Load-ProjectXml -ProjectPath $projectPath
        $projectModified = $false
    }

    if ($hasMoveRequest -and $moveChanged) {
        Write-RadOk "Movimentação virtual concluída com sucesso no cbproj."
        Write-RadWarn "Se este mesmo projeto estiver aberto no RAD Studio, feche-o e abra-o novamente para o Project Manager refletir a alteração."
    }

    # --add-code-file foo.pas:
    # depois de efetivamente registrar DelphiCompile no cbproj, já gera HPP/OBJ
    # para o target ativo e cadastra o HPP.
    foreach ($codeFile in $options.AddCodeFiles) {
        if ([System.IO.Path]::GetExtension([string]$codeFile) -ine ".pas") {
            continue
        }

        [void](Invoke-SpecificDelphiHppGeneration `
            -Document $document `
            -ProjectPath $projectPath `
            -Platform $runtimePlatform `
            -Config $runtimeConfig `
            -PasArgument ([string]$codeFile) `
            -Modified ([ref]$projectModified))
    }

    if (-not [string]::IsNullOrWhiteSpace($newDelphiPascalPath)) {
        [void](Invoke-SpecificDelphiHppGeneration `
            -Document $document `
            -ProjectPath $projectPath `
            -Platform $runtimePlatform `
            -Config $runtimeConfig `
            -PasArgument $newDelphiPascalPath `
            -Modified ([ref]$projectModified))
    }

    foreach ($pasFile in $options.GenerateDelphiHppFiles) {
        [void](Invoke-SpecificDelphiHppGeneration `
            -Document $document `
            -ProjectPath $projectPath `
            -Platform $runtimePlatform `
            -Config $runtimeConfig `
            -PasArgument ([string]$pasFile) `
            -Modified ([ref]$projectModified))
    }

    if ($projectModified) {
        Save-ProjectXmlWithBackup -Document $document -ProjectPath $projectPath
        $document = Load-ProjectXml -ProjectPath $projectPath
        $projectModified = $false
    }

    if ($options.ShowDependencies) {
        Show-ProjectDependencies -Document $document -ProjectPath $projectPath
    }

    if ($null -eq $options.Action) {
        Write-RadOk "Operação concluída."
        return
    }

    $outputDirectory = Find-OutputDirectory `
        -ProjectDirectory $projectDirectory `
        -Platform $runtimePlatform `
        -Config $runtimeConfig

    if ($options.Action -eq "Clean" -or $options.Action -eq "CleanAll") {
        if ($null -eq $outputDirectory) {
            Write-RadInfo "Nenhuma pasta '$runtimeConfig' encontrada para '$runtimePlatform'. Nada para limpar."
            return
        }

        Remove-ProjectArtifacts `
            -OutputDirectory $outputDirectory `
            -Document $document `
            -ProjectPath $projectPath `
            -IncludeObjects ($options.Action -eq "CleanAll")

        return
    }

    if ($options.Action -eq "Make" -or $options.Action -eq "Build") {
        if ($null -eq $outputDirectory) {
            Write-RadInfo "Pasta de saída '$runtimeConfig' não existe. Pulando limpeza e partindo para a compilação."
        }
        else {
            Remove-ProjectArtifacts `
                -OutputDirectory $outputDirectory `
                -Document $document `
                -ProjectPath $projectPath `
                -IncludeObjects ($options.Action -eq "Build")
        }

        # O Build completo acabou de remover os OBJ; portanto a etapa Delphi
        # obrigatoriamente vem DEPOIS da limpeza e ANTES de qualquer C++.
        Invoke-AllRegisteredDelphiInteropUnits `
            -Document $document `
            -ProjectPath $projectPath `
            -Platform $runtimePlatform `
            -Config $runtimeConfig

        Invoke-ProjectBuildAction `
            -Document $document `
            -ProjectPath $projectPath `
            -Platform $runtimePlatform `
            -Config $runtimeConfig `
            -Target $options.Action `
            -VerboseOutput $options.Verbose

        Write-RadOk "$($options.Action) concluído com sucesso. 🚀🚀🚀"

        if ($options.Run) {
            $outputDirectory = Find-OutputDirectory `
                -ProjectDirectory $projectDirectory `
                -Platform $runtimePlatform `
                -Config $runtimeConfig

            if ($null -eq $outputDirectory) {
                Throw-RadError "Compilou, mas não consegui localizar a pasta de saída para executar o EXE."
            }

            $exe = Find-GeneratedExecutable `
                -OutputDirectory $outputDirectory `
                -Document $document `
                -ProjectPath $projectPath

            if ($null -eq $exe) {
                Throw-RadError "Compilou, mas não consegui determinar qual EXE executar em '$outputDirectory'."
            }

            Write-RadInfo "Executando sem debugger: $exe"

            Start-Process `
                -FilePath $exe `
                -WorkingDirectory (Split-Path -Parent $exe)
        }

        return
    }

    if ($options.Action -eq "CodeFile") {
        # MakeOne também pode incluir HPP gerado de Delphi; garante que todas
        # as Units Pascal estejam atualizadas primeiro.
        Invoke-AllRegisteredDelphiInteropUnits `
            -Document $document `
            -ProjectPath $projectPath `
            -Platform $runtimePlatform `
            -Config $runtimeConfig

        Invoke-CodeFileBuild `
            -Document $document `
            -ProjectPath $projectPath `
            -Platform $runtimePlatform `
            -Config $runtimeConfig `
            -CodeFileArgument $options.CodeFile `
            -VerboseOutput $options.Verbose

        Write-RadOk "Compilação da unidade concluída."
        return
    }

    Throw-RadError "Ação não implementada: $($options.Action)"
}
catch {
    if ($script:JsonOutputRequested) {
        [PSCustomObject]@{
            schemaVersion = 1
            ok = $false
            error = [PSCustomObject]@{
                message = $_.Exception.Message
                type = $_.Exception.GetType().FullName
            }
        } | ConvertTo-Json -Depth 8 | Write-Output
    }
    else {
        Write-Host ""
        Write-RadError $_.Exception.Message
    }

    $script:ExitCode = 1
}
finally {
    if (-not $script:JsonOutputRequested) {
        Write-Host ""
        Write-Host (
            " ⏳ Tempo decorrido: {0} ⏱️" -f `
            (Format-ElapsedTime -Elapsed $script:ExecutionTimer.Elapsed)
        ) -ForegroundColor Cyan
    }
}

if ($null -ne $script:ExitCode) {
    exit $script:ExitCode
}

exit 0
