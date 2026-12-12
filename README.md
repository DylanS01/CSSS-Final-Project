# Client Side Server Side Scripting
# Final Project
# By Dylan Shepherd
#
# --- About My Project ---
# My final project concept was to create a website where a user has a prompt to draw an animal on a pixel grid.
# The website would display drawings by multiple users on the main page and drawing canvases would be a separate page that is linked to
# The niche that this idea fill is that of an art project for the engagement and sake of community
# The site is intended for anyone and everyone to use and share ideas with using their art.
# The pixelized drawing style was conceived due to the fact that this project is a prototype built in an academic setting.
# The bones of the project were built directly ON TOP OF the lecture 21 that we worked with in-class.
# My goal was to modify as much of the already existing project to fit my vision of what I wanted my final project to be.
# I chose to go this direction due to poor planning and the time constraints that I have created for myself.
#
# --- Setup Instructions ---
# Because the project is built on the bones of Lecture 21, the setup commands are similar.
# Nodepackagemanger needs installed using 'npm install'
# seed.js needs to be run using 'node seed.js' to fill the sql lite database with an initial entry.
# The server can be run using 'node --watch.js'
# In another open console, run 'npm run dev'
# Press h + enter or use the in-console link to open the site after running 'npm run dev'
#
# --- AI Disclosure ---
# Because I am working on this project within the confines of 3-4 hours,
# I will be using AI to build parts of my project and expedite the process.
# None of this README is AI generated; Only the specified pieces of code explained below.
# I will be using my OWN original concepts for what needs to be done on a general technical level
# I will specify exactly where I use AI to generate code and for what purpose
# I will explain how I implemented the AI generated code.
# The AI model that I will be using to assist me is Google Gemini.
# If I use AI generation somewhere, I will put it in the Build Process section below and label it 'AI USAGE'
#
# --- Project Build Process ---
# I have started by stripping down the Lecture 21 example to its bare bones and setting it up to support my project idea
# Many of the original functions pertaining to animals were deleted and a lot of variables/refs have been repurposed
# AnimalCard and NewAnimalForm have been repurposed. Appheader has been removed.
# Shelter database and schema have been repurposed.
# I started experimenting the database. Since a hex value is six characters like '000000' I put 64 of them as an sql variable.
# This is very bad for memory, but workable for a prototype
# The hex data is to color the 64 pixels that will be generated in a canvas. Loading the data will be coloring the canvas.
# Changing the data will be modifying the hex values
# 
# AI USAGE
# Because I want to load the canvases very similarly to how animals were loaded, I need to find a way to load and unload the hex values
# At this point, I gave a prompt of how I wanted the App.vue to function with the rest of the project.
# I did have Gemini generate an entirely new version of App.vue to use that had all the functions that I prompted it for.
# I chose to do this due to time constraints; I am not proud of it.
# This is not the way that I would choose to build this project and I fully expect to lose credit for having the AI do this workload.
# The best that I can compensate for this is to explain what Gemini has made with my own words and understandings
# I have added comments in the app.vue script to explain what is going on in my own words.
# No other script outside of app.vue has used AI generation.
#
# Personal Reflection
# What the AI was able to generate was very close to my original vision, it has the features that I came up with and prompted for.
# I am sad to not have been able to write the App.vue functions myself.
# One difference between the AI output and my vision for the project is that I wanted people to enter
# the website and be assigned an animal to draw when they go to a canvas.