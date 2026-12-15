---
layout: post
title: SolidWorks is dead - The rise of AI CAD
image: assets/img/postMedia/AI_CAD/FreeCAD-MCP.jpeg
math: false
description: Explore how AI is revolutionizing CAD design, challenging SolidWorks'
  dominance and offering a more accessible alternative for creators.
tags:
- AI CAD
- SolidWorks
- FreeCAD
- CAD software
- parametric modeling
- 3D modeling
- AI in design
- digital fabrication
- maker community
- AutoCAD
- subscription model
- STL conversion
- design workflow
- engineering software
- technology trends.
categories:
- DIY
- Tip Of The Week
- Technology
- AI Tools
date: 2026-12-15 12:53 -0800
---
## First taste is for free

Last year I was sad to find that AutoDesk had (in 2020) changed their minds on supporting makers and were going to charge for many previously free features of AutoCAD Fusion 360. This got a lot of hobbyists like myself a bit upset (whaaaa my free thing is charging me for its awesomeness... whaaa.)

## Trying out the big boy software

This led me to consider using a more full fledged professional option if I was going to switch and relearn a CAD software... as well as be spending cash on a once or twice a year software. I was lucky enough to have gotten spam mail telling me about a deal for SolidWorks subscriptions for makers that were $50 for the year! If you don't realize how good a deal this is then let me lay it out. SolidWorks is arguably the most comprehensive and professional CAD, Assembly Simulation, and CAM (CNC) software. It is truly a full ecosystem for the big boys to play with and is very impressive if you have years to learn it.

However, even a non-professional standard seat costs $2,820 per year currently. So them making a foray into the Maker market and offering us a $50 seat is amazing..... at the time.

## It's not Rocket Science

I may have come from an Architecture background, and previously had been an expert CAD draftsman in AutoDesk's AutoCAD and DataCAD... but my Physics Doctorate wife also has quite a handle on CAD, especially SolidWorks.

## Re-Re-Learning SolidWorks, a yearly event.

![How to grow the bracket]({{ site.postMedia }}/AI_CAD/BracketHeightQuestion.gif){:width="200" .right}

So a year after I'd re-learned CAD in SolidWorks... and since not touched the thing in the following nine months, I had a need to use CAD again.

I had downloaded a model for an under-desk mounting bracket for my KVM to rid the desktop of unsightly wires. However I wanted to take the STL it provided and alter it to fit the height of my device, which was slightly taller.

## SolidWorks Sucks for Newbies

This is where the frustration began. The software is designed for parametric modeling, and working with mesh files like STLs is unintuitive. I knew I could import the STL and attempt to convert it to a solid body, but this process was far from obvious and required a lot of trial and error.

**Side note:** *SolidWorks has gotten quite a bit of criticism over the years for its steep prices and newish subscription model. This only added to my frustration as a hobbyist trying to make use of professional-grade software, and likely will contribute to eventual turn towards AI-assisted CAD solutions using free tools.*

## FreeCad

I decided to give [FreeCAD](https://www.freecad.org/) a try. FreeCAD is an open-source parametric CAD software that has been developed for about 30yrs, and has a strong community of contributors and users. It is available on Linux which is my personal laptop platform so for those two reasons I decided to give it a shot. It offers a lot of the functionality of SolidWorks without the hefty price tag, and it has a more forgiving learning curve for newcomers.

However, even with FreeCAD, I could not figure out how to get the STL into a usable solid body for modification. I'd spent 1.5 hours trying different approaches and consulting forums, but nothing seemed to work. ![Frustration]({{ site.postMedia }}/AI_CAD/SolidWorksFrustration.png){:width="200" .right}

I eventually gave up in frustration and stormed upstairs to complain to my wife, who cares very little about my CAD woes but has been a SolidWorks user for decades and used it at a high level of competence in her work. So I risked her ire by venting viciously against SolidWorks and complained like a baby until she finally sighed and said, "Why don't you try AI? I haven't used SolidWorks since connecting an MCP to Rhino and using Claude to do the heavy lifting for me. Also, get the hell out of my office." *OK, so that last line might not have been said, but it was felt.*

## AI to the Rescue

After my wife's suggestion, I decided to give AI a try for my CAD needs. I had heard about an MCP for FreeCAD, named [neka-nat/freecad-mcp](https://github.com/neka-nat/freecad-mcp), which is very creative naming if I do say so. I started looking through the README and documentation to understand how to install it, when I realized I only needed to throw an LLM at it. Honestly as soon as I typed the URL in the LLM Terminal it took approximately 30 seconds for it to install the MCP successfully.

I tested it with the prompt "Make a pyramid in the current FreeCad document." ![Pyramid Result]({{ site.postMedia }}/AI_CAD/FreeCAD-MCP.jpeg){:width="200" .right}

To my amazement, even in retrospect this was pretty obvious and expected, the AI understood the command perfectly and created a pyramid in the document without any further input from me. This was a game-changer, as it demonstrated that I could leverage AI to handle complex CAD tasks that were previously frustrating and time-consuming, while making smaller changes myself if I so desired.

![STL to finished model]({{ site.postMedia }}/AI_CAD/Finished-bracket.png){:width="200" .right}

This seems like a simple step. We still needed to test it against the more complex task of converting an STL into a solid body, which had been the source of my initial frustration. I took the STL file I had been struggling with and prompted the AI to convert it into a solid body within FreeCAD, and described what the part was, and that I wanted it to accommodate a larger device of 45mm tall. It succeeded without any further input from me.

This was 15min from being tossed out of my wifes office to starting a new 3D print.

## A clean sweep

Now I have all my devices mounted underneath the desk, and my workspace is much cleaner and more organized. No ugly wires to get in the way, and I can focus on my work without distractions.

![Clean Desktop]({{ site.postMedia }}/AI_CAD/cleandesktop.jpg)

## Conclusion

I don't see why anyone will be sticking with traditional CAD workflows when AI can handle complex tasks so efficiently. The combination of FreeCAD and AI has transformed my approach to 3D modeling, making it faster, less frustrating, and more enjoyable. I can now focus on the creative aspects of design while letting AI handle the tedious and repetitive work.

I also don't have to struggle with the yearly relearning of CAD operations as a consequence of using the software only sporadically, since the AI can guide me through the necessary steps and remember the workflow for me.

In summary, AI-driven CAD is a game-changer, and I believe it will soon become the standard approach for 3D modeling and design. Traditional CAD software may not be dead yet, but its dominance is certainly being challenged by the capabilities of AI. I'm going to bet that SolidWorks is in for a challenging period of competition sooner rather than later.
