Your input is a 2D representation of the contents of a special box, and it is up to you to simulate the trajectory of a particle through the box. The box is partially empty ( .) and further filled with mirrors ( /and \) and spinners ( +). A particle will always enter the box on the left and can only exit the box on the right . Below is an example of a 10x10 box.

/.\\\\\+/\
\+++\.+.\.
/+\\\////\
/+/\+\+\\\
++\+/.\.\+
\.\/++//++
//.\..+/..
+\+++/\+/+
/++++/.\+/
//+\\.\+..


The scientists have already discovered that snow atoms have a number of unique properties. For instance, they can only move in four directions: left, right, up, or down. They also have a so-called L-spin and R-spin . The spins are always 1 + modulo 23 , so between 1 and 23 inclusive. Every time a particle spins to the left, the L-spin is increased by 1 ( l = l % 23 + 1). The same applies to the R-spin when a particle spins to the right. A particle spins when it hits a mirror, spinner, or the side of the box.

A turn is always from the perspective of the particle. For example, a particle moves downwards and turns to the left. As a result of the turn, the particle now moves to the right.

How a particle rotates when it hits a mirror depends on the tilt of the mirror and the direction in which the particle moves. For example, if a particle moves to the right and /hits a mirror, it will rotate to the left and continue moving upwards. If a particle hits the same mirror from below, it will rotate to the right and continue moving to the right.

In a collision with a spinner , how a particle continues depends on its current L-spin land R-spin :r

Then l < rthe particle turns to the left.
Then l > rthe particle turns to the right.
If l == rso, the particle does not rotate.
After a collision with a mirror or spinner, the mirror or spinner is destroyed, preventing a particle from colliding with it again. However, when a particle leaves the box, the mirrors and spinners regenerate.

In the event of a collision with a side , the following rules apply:

Upon a collision with the top, the particle rotates to the right.
Upon a collision with the bottom, the particle rotates to the left.
Upon a collision with the left side, the particle rotates to the right when it is in the top half of the box, and otherwise to the left.
On the right side, no collision occurs, and the particle leaves the box.
Furthermore, a particle has an energy level that scientists are curious about. The energy level of a particle changes only when a particle leaves the box. The new energy level, given the current energy level e, L-spin land R-spin ris (e + l * r) % 94905947.

The L-spin, R-spin, and energy are properties that are "remembered" by the particle.

Now the scientists have devised an experiment: they have connected the right side of the box to the left side. Every time a particle leaves the box on the right in row , yit re-enters the box on the left in row y. The scientists place one particle moving to the right with an L-spin of 1, an R-spin of 1, and an energy level of 0 in the box on the top row. For the example input, values ​​are given below for the first few times the particle passed through the box.

 i |  y |  l |  r |   e
---+----+----+----+-----
 0 |  0 |  1 |  1 |   0
 1 |  4 | 10 | 10 | 100
 2 |  4 |  2 |  2 | 104
 3 |  4 | 17 | 17 | 393
 4 |  9 | 15 | 11 | 558
iis the number of times the particle has left the box and yis the index of the row where the particle will enter the box. The energy of the particle after it leaves the box for the 10th time is 1686.

What is the energy level of the particle after it has left the box for the 10th time?


