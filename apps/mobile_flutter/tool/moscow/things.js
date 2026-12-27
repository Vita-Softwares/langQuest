import { Group, MeshBasicMaterial, Mesh, PlaneGeometry } from 'three';
import { Shapes, canvasMap, sign } from './shapes.js';

const navy = 0x213053,
  cream = 0xffedbf,
  red = 0xd53635,
  gold = 0xffbc27,
  wood = 0xa84a26,
  green = 0x0b7868,
  blue = 0x3063c7,
  pink = 0xf27f9b,
  steel = 0xaebccb,
  sky = 0x8fd0e8;

/** One model per errand object, under its name in `Thing` (stories.dart).
 *  Each stands on the pavement at y = 0, between 0.45 m and 1.3 m tall, and
 *  reads from the side the player comes from. */
export const things = {
  alarm(s) {
    s.oval(red, 0, 0.42, 0, 0.32, 0.32, 0.15);
    s.oval(cream, 0, 0.42, 0.06, 0.26, 0.26, 0.11);
    s.rod(navy, [0, 0.42, 0.17], [0, 0.6, 0.17], 0.02);
    s.rod(navy, [0, 0.42, 0.17], [0.12, 0.38, 0.17], 0.02);
    for (const d of [-1, 1]) {
      s.oval(gold, 0.19 * d, 0.77, 0, 0.12, 0.09, 0.1);
      s.rod(navy, [0.16 * d, 0.2, 0], [0.25 * d, 0, 0], 0.035);
    }
  },
  badge(s) {
    s.oval(gold, 0, 0.55, 0, 0.3, 0.3, 0.05);
    s.oval(navy, 0, 0.55, 0.02, 0.24, 0.24, 0.05);
    for (let j = 0; j < 5; j++) {
      const t = (j * 2 * Math.PI) / 5;
      s.rod(cream, [0, 0.55, 0.07], [0.16 * Math.sin(t), 0.55 + 0.16 * Math.cos(t), 0.07], 0.034);
    }
    for (const d of [-1, 1]) s.rod(red, [0.08 * d, 0.3, -0.02], [0.17 * d, 0, -0.02], 0.065, 4);
  },
  ball(s) {
    s.oval(red, 0, 0.29, 0, 0.29, 0.29, 0.29);
    s.ring(cream, 0, 0.29, 0, 0.288, 0.288, 0.024, Math.PI / 2);
    s.ring(cream, 0, 0.29, 0, 0.288, 0.288, 0.024);
  },
  basket(s) {
    s.tube(0xd99a4e, 0, 0.2, 0, 0.36, 0.26, 0.4, 14);
    s.ring(wood, 0, 0.4, 0, 0.36, 0.36, 0.035, Math.PI / 2);
    s.ring(wood, 0, 0.42, 0, 0.32, 0.4, 0.03);
    for (const [x, z, c] of [
      [-0.16, 0.08, red],
      [0.15, 0.1, gold],
      [0, -0.12, 0x6cae4c],
      [0.02, 0.17, red],
    ])
      s.oval(c, x, 0.44, z, 0.13, 0.13, 0.13);
  },
  bell(s) {
    s.tube(gold, 0, 0.44, 0, 0.13, 0.32, 0.46, 16);
    s.oval(gold, 0, 0.67, 0, 0.14, 0.12, 0.14);
    s.ring(wood, 0, 0.23, 0, 0.32, 0.32, 0.04, Math.PI / 2);
    s.oval(wood, 0, 0.17, 0, 0.09, 0.09, 0.09);
    s.ring(gold, 0, 0.85, 0, 0.08, 0.08, 0.026);
  },
  binoculars(s) {
    for (const d of [-1, 1]) {
      s.tube(navy, 0.15 * d, 0.4, 0, 0.09, 0.15, 0.5, 14);
      s.tube(sky, 0.15 * d, 0.14, 0, 0.13, 0.13, 0.04, 14);
      s.tube(gold, 0.15 * d, 0.66, 0, 0.1, 0.1, 0.05, 14);
    }
    s.box(navy, 0, 0.46, 0, 0.18, 0.15, 0.1);
  },
  book(s) {
    s.box(cream, 0, 0.36, 0, 0.44, 0.62, 0.12, 0, 0, 0.09);
    s.box(blue, 0, 0.36, 0.075, 0.5, 0.68, 0.04, 0, 0, 0.09);
    s.box(blue, 0, 0.36, -0.075, 0.5, 0.68, 0.04, 0, 0, 0.09);
    s.box(gold, 0.01, 0.46, 0.1, 0.3, 0.09, 0.02, 0, 0, 0.09);
    s.box(gold, -0.02, 0.25, 0.1, 0.16, 0.04, 0.02, 0, 0, 0.09);
  },
  box(s) {
    s.round(gold, 0, 0.264, 0, 0.68, 0.48, 0.478);
    s.box(red, 0, 0.265, 0, 0.138, 0.489, 0.491);
    s.ring(gold, 0, 0.715, 0, 0.164, 0.164, 0.049);
  },
  // The button of a coat, on its edge: it was a push button on a post.
  button(s) {
    s.tube(red, 0, 0.35, 0, 0.3, 0.3, 0.08, 22, Math.PI / 2);
    s.ring(wood, 0, 0.35, 0, 0.29, 0.29, 0.058);
    for (const x of [-1, 1])
      for (const y of [-1, 1])
        s.tube(cream, 0.082 * x, 0.35 + 0.082 * y, 0, 0.042, 0.042, 0.1, 9, Math.PI / 2);
  },
  camera(s) {
    s.round(navy, 0, 0.3, 0, 0.66, 0.42, 0.26);
    s.box(steel, 0, 0.45, 0, 0.67, 0.1, 0.27);
    s.oval(steel, 0, 0.27, 0.13, 0.17, 0.17, 0.08);
    s.oval(sky, 0, 0.27, 0.19, 0.12, 0.12, 0.05);
    s.box(navy, 0.02, 0.56, 0, 0.2, 0.11, 0.18);
    s.oval(red, 0.23, 0.53, 0, 0.05, 0.05, 0.05);
  },
  coat(s) {
    s.rod(wood, [0, 0, 0], [0, 1.16, 0], 0.035);
    s.rod(wood, [-0.25, 0.02, 0.12], [0.25, 0.02, -0.12], 0.03);
    s.rod(wood, [-0.25, 0.02, -0.12], [0.25, 0.02, 0.12], 0.03);
    s.round(green, 0, 0.68, 0, 0.5, 0.76, 0.22);
    for (const d of [-1, 1]) s.rod(green, [0.22 * d, 0.98, 0], [0.35 * d, 0.5, 0.03], 0.075);
    s.box(cream, 0, 0.66, 0.115, 0.03, 0.66, 0.02);
    s.oval(gold, 0, 1.17, 0, 0.055, 0.055, 0.055);
  },
  cup(s) {
    s.tube(cream, 0, 0.03, 0, 0.36, 0.28, 0.05, 16);
    s.tube(red, 0, 0.27, 0, 0.26, 0.17, 0.42, 16);
    s.tube(0x7a3f1d, 0, 0.475, 0, 0.22, 0.22, 0.03, 16);
    s.ring(red, 0.28, 0.29, 0, 0.11, 0.13, 0.036);
    s.box(cream, 0, 0.36, 0, 0.36, 0.05, 0.36);
  },
  doll(s) {
    s.oval(red, 0, 0.3, 0, 0.27, 0.32, 0.27);
    s.oval(red, 0, 0.7, 0, 0.2, 0.22, 0.2);
    s.oval(cream, 0, 0.7, 0.07, 0.15, 0.16, 0.15);
    s.oval(gold, 0, 0.31, 0.12, 0.19, 0.22, 0.17);
    for (const d of [-1, 1]) {
      s.oval(navy, 0.055 * d, 0.73, 0.21, 0.022, 0.03, 0.02);
      s.oval(pink, 0.09 * d, 0.66, 0.19, 0.035, 0.03, 0.025);
    }
    for (const [x, y] of [
      [0, 0.38],
      [-0.08, 0.28],
      [0.08, 0.28],
    ])
      s.oval(red, x, y, 0.28, 0.045, 0.045, 0.03);
  },
  drum(s) {
    s.tube(red, 0, 0.3, 0, 0.34, 0.34, 0.42, 18);
    s.tube(cream, 0, 0.53, 0, 0.35, 0.35, 0.05, 18);
    s.tube(gold, 0, 0.08, 0, 0.36, 0.36, 0.06, 18);
    s.tube(gold, 0, 0.49, 0, 0.36, 0.36, 0.05, 18);
    s.rod(wood, [-0.3, 0.6, 0.1], [0.14, 0.64, -0.1], 0.026);
    s.rod(wood, [0.3, 0.6, 0.14], [-0.1, 0.66, -0.06], 0.026);
  },
  film(s) {
    s.ring(navy, 0, 0.42, 0, 0.34, 0.34, 0.06);
    s.oval(steel, 0, 0.42, 0, 0.32, 0.32, 0.05);
    for (let j = 0; j < 5; j++) {
      const t = (j * 2 * Math.PI) / 5;
      s.oval(navy, 0.19 * Math.sin(t), 0.42 + 0.19 * Math.cos(t), 0.04, 0.075, 0.075, 0.03);
    }
    s.oval(gold, 0, 0.42, 0.05, 0.05, 0.05, 0.03);
    s.box(navy, 0.24, 0.045, 0.05, 0.5, 0.07, 0.02, -0.4);
  },
  fish(s) {
    s.tube(sky, 0, 0.16, 0, 0.36, 0.3, 0.3, 16);
    s.oval(steel, 0, 0.5, 0, 0.3, 0.17, 0.1);
    s.facet(blue, -0.35, 0.52, 0, 0.13, 0.17, 0.05);
    s.oval(cream, 0.05, 0.45, 0.03, 0.2, 0.1, 0.09);
    s.oval(navy, 0.2, 0.54, 0.09, 0.03, 0.03, 0.02);
  },
  flag(s) {
    s.rod(wood, [-0.3, 0, 0], [-0.3, 1.25, 0], 0.028);
    s.oval(gold, -0.3, 1.27, 0, 0.05, 0.05, 0.05);
    for (let j = 0; j < 4; j++)
      s.box(j % 2 ? cream : red, -0.2 + j * 0.17, 1.02 - j * 0.012, 0, 0.175, 0.36, 0.03);
  },
  flowers(s) {
    s.tube(cream, 0, 0.2, 0, 0.12, 0.05, 0.4, 10);
    for (const [x, y, z, c] of [
      [0, 0.72, 0, red],
      [-0.17, 0.63, 0.04, pink],
      [0.17, 0.64, 0.02, gold],
      [-0.07, 0.56, 0.14, gold],
      [0.09, 0.54, 0.14, pink],
    ]) {
      s.rod(green, [0, 0.36, 0], [x, y, z], 0.018);
      s.oval(c, x, y, z, 0.105, 0.09, 0.105);
      s.oval(cream, x, y + 0.04, z + 0.06, 0.035, 0.035, 0.035);
    }
    s.box(red, 0, 0.3, 0, 0.2, 0.06, 0.2);
  },
  gloves(s) {
    for (const d of [-1, 1]) {
      s.oval(blue, 0.17 * d, 0.42, 0, 0.13, 0.22, 0.08);
      s.oval(blue, 0.31 * d, 0.36, 0.02, 0.05, 0.1, 0.05);
      s.tube(cream, 0.17 * d, 0.17, 0, 0.1, 0.1, 0.13, 12);
    }
  },
  hat(s) {
    s.tube(wood, 0, 0.27, 0, 0.02, 0.18, 0.54, 10);
    s.oval(navy, 0, 0.66, 0, 0.24, 0.2, 0.24);
    s.ring(red, 0, 0.6, 0, 0.23, 0.23, 0.036, Math.PI / 2);
    s.tube(navy, 0, 0.56, 0, 0.38, 0.38, 0.035, 18);
  },
  headphones(s) {
    s.ring(navy, 0, 0.45, 0, 0.27, 0.3, 0.04);
    for (const d of [-1, 1]) {
      s.oval(red, 0.27 * d, 0.36, 0, 0.09, 0.15, 0.14);
      s.oval(navy, 0.22 * d, 0.36, 0, 0.06, 0.13, 0.12);
    }
    s.box(steel, 0, 0.06, 0, 0.4, 0.12, 0.3);
  },
  key(s) {
    s.ring(gold, 0, 0.68, 0, 0.163, 0.163, 0.044);
    s.rod(gold, [0, 0.51, 0], [0, 0.06, 0], 0.04);
    s.box(gold, 0.08, 0.12, 0, 0.17, 0.068, 0.06);
    s.box(gold, 0.06, 0.25, 0, 0.13, 0.06, 0.06);
  },
  lamp(s) {
    s.tube(wood, 0, 0.04, 0, 0.2, 0.22, 0.08, 14);
    s.rod(gold, [0, 0.06, 0], [0, 0.66, 0], 0.03);
    s.tube(0xfff0a8, 0, 0.78, 0, 0.17, 0.32, 0.36, 16);
    s.oval(0xfffbe0, 0, 0.62, 0, 0.1, 0.09, 0.1);
  },
  letter(s) {
    s.box(cream, 0, 0.36, 0, 0.72, 0.48, 0.05, -0.16);
    s.rod(wood, [-0.34, 0.58, 0.01], [0, 0.35, 0.07], 0.016, 4);
    s.rod(wood, [0.34, 0.58, 0.01], [0, 0.35, 0.07], 0.016, 4);
    s.oval(red, 0, 0.35, 0.07, 0.07, 0.07, 0.03);
  },
  map(s) {
    for (let j = 0; j < 4; j++)
      s.box(
        [0xe9f0c3, 0xcfe3a5][j % 2],
        -0.3 + j * 0.2,
        0.38,
        0,
        0.205,
        0.58,
        0.03,
        0,
        j % 2 ? 0.35 : -0.35,
      );
    s.rod(blue, [-0.38, 0.26, 0.06], [0.02, 0.4, 0.06], 0.02, 5);
    s.rod(blue, [0.02, 0.4, 0.06], [0.36, 0.31, 0.06], 0.02, 5);
    s.oval(red, 0.14, 0.5, 0.07, 0.05, 0.05, 0.03);
  },
  mic(s) {
    s.tube(navy, 0, 0.03, 0, 0.22, 0.24, 0.05, 14);
    s.rod(steel, [0, 0.05, 0], [0, 0.94, 0], 0.024);
    s.tube(navy, 0, 0.98, 0, 0.075, 0.05, 0.22, 12);
    s.oval(steel, 0, 1.13, 0, 0.11, 0.12, 0.11);
    s.ring(red, 0, 1.06, 0, 0.08, 0.08, 0.02, Math.PI / 2);
  },
  needle(s) {
    s.oval(red, 0, 0.17, 0, 0.27, 0.2, 0.27);
    for (let j = 0; j < 6; j++) {
      const t = (j * Math.PI) / 3;
      s.rod(green, [0, 0.38, 0], [0.24 * Math.cos(t), 0.2, 0.24 * Math.sin(t)], 0.013, 4);
    }
    s.rod(steel, [0.05, 0.3, 0], [0.26, 0.92, 0], 0.02);
    s.ring(steel, 0.29, 1, 0, 0.028, 0.08, 0.012);
    s.rod(gold, [0.29, 1, 0], [-0.2, 0.62, 0.08], 0.013, 4);
  },
  oars(s) {
    for (const d of [-1, 1]) {
      s.rod(wood, [0.3 * d, 0, 0], [-0.17 * d, 1.02, 0.04 * d], 0.03);
      s.oval(red, -0.23 * d, 1.14, 0.045 * d, 0.1, 0.2, 0.03);
    }
  },
  phone(s) {
    s.round(navy, 0, 0.4, 0, 0.38, 0.72, 0.07, -0.1);
    s.box(sky, 0, 0.42, 0.038, 0.32, 0.56, 0.02, -0.1);
    s.box(cream, 0, 0.5, 0.045, 0.22, 0.06, 0.02, -0.1);
    s.box(green, 0, 0.38, 0.055, 0.22, 0.06, 0.02, -0.1);
    s.oval(steel, 0, 0.1, 0.07, 0.03, 0.03, 0.015);
  },
  photo(s) {
    s.round(cream, 0, 0.45, 0, 0.83, 0.78, 0.069);
    s.box(blue, 0, 0.48, 0, 0.724, 0.56, 0.084);
    for (let j = 0; j < 5; j++) {
      const t = (j * 2 * Math.PI) / 5;
      s.rod(cream, [0, 0.48, 0.054], [0.19 * Math.sin(t), 0.48 + 0.19 * Math.cos(t), 0.054], 0.041);
    }
  },
  pie(s) {
    s.tube(steel, 0, 0.03, 0, 0.42, 0.34, 0.05, 18);
    s.tube(0xdc9345, 0, 0.14, 0, 0.36, 0.33, 0.18, 18);
    s.oval(0xf0b65f, 0, 0.23, 0, 0.35, 0.12, 0.35);
    for (const k of [-0.15, 0, 0.15]) {
      s.rod(wood, [k, 0.33, -0.24], [k, 0.33, 0.24], 0.018, 4);
      s.rod(wood, [-0.24, 0.335, k], [0.24, 0.335, k], 0.018, 4);
    }
    s.oval(red, 0, 0.38, 0, 0.06, 0.06, 0.06);
  },
  plant(s) {
    s.tube(0xc4623a, 0, 0.18, 0, 0.24, 0.17, 0.36, 12);
    s.tube(0xd97a4d, 0, 0.36, 0, 0.27, 0.27, 0.07, 12);
    s.rod(green, [0, 0.36, 0], [0, 0.75, 0], 0.026);
    for (const [x, y, z, r] of [
      [-0.17, 0.62, 0.05, 0.7],
      [0.17, 0.7, 0.05, -0.7],
      [0, 0.86, 0, 0],
      [0.04, 0.58, 0.17, -0.3],
    ])
      s.oval(0x46a04b, x, y, z, 0.09, 0.18, 0.05, 0, 0, r);
  },
  poster(s) {
    for (const d of [-1, 1]) s.rod(wood, [0.3 * d, 0, 0.08], [0.24 * d, 1.1, -0.04], 0.026);
    s.rod(wood, [0, 0, -0.32], [0, 1.02, -0.05], 0.026);
    s.box(cream, 0, 0.68, 0, 0.62, 0.8, 0.03, -0.1);
    s.box(red, 0, 0.93, 0, 0.5, 0.15, 0.04, -0.1);
    s.oval(gold, 0, 0.64, 0.035, 0.15, 0.15, 0.02);
    s.box(navy, 0, 0.4, 0.045, 0.42, 0.05, 0.02, -0.1);
  },
  radio(s) {
    s.round(wood, 0, 0.26, 0, 0.78, 0.5, 0.26);
    s.oval(cream, -0.19, 0.26, 0.12, 0.16, 0.16, 0.04);
    s.box(cream, 0.18, 0.34, 0.13, 0.27, 0.12, 0.03);
    for (const x of [0.1, 0.26]) s.oval(gold, x, 0.16, 0.13, 0.045, 0.045, 0.035);
    s.rod(steel, [0.28, 0.48, -0.05], [0.46, 1, -0.05], 0.014, 5);
    s.oval(red, 0.46, 1.01, -0.05, 0.03, 0.03, 0.03);
  },
  scarf(s) {
    s.ring(red, 0, 0.42, 0, 0.23, 0.18, 0.075);
    s.box(red, -0.08, 0.17, 0.06, 0.15, 0.36, 0.06, 0, 0, 0.12);
    s.box(red, 0.11, 0.19, 0.06, 0.15, 0.32, 0.06, 0, 0, -0.16);
    for (const [x, r] of [
      [-0.09, 0.12],
      [0.12, -0.16],
    ])
      for (const y of [0.09, 0.19]) s.box(cream, x, y, 0.07, 0.155, 0.045, 0.065, 0, 0, r);
  },
  skates(s) {
    for (const d of [-1, 1]) {
      s.round(cream, 0.19 * d, 0.36, -0.03, 0.2, 0.42, 0.22);
      s.round(cream, 0.19 * d, 0.2, 0.08, 0.2, 0.16, 0.42);
      s.box(steel, 0.19 * d, 0.05, 0.05, 0.03, 0.08, 0.52);
      s.box(navy, 0.19 * d, 0.115, 0.05, 0.18, 0.03, 0.42);
      s.box(red, 0.19 * d, 0.42, 0.085, 0.1, 0.04, 0.02);
    }
  },
  suitcase(s) {
    s.round(0xc4552f, 0, 0.32, 0, 0.82, 0.54, 0.27);
    for (const d of [-1, 1]) {
      s.box(gold, 0.26 * d, 0.32, 0, 0.07, 0.56, 0.285);
      s.oval(navy, 0.3 * d, 0.03, 0, 0.05, 0.05, 0.05);
    }
    s.ring(navy, 0, 0.61, 0, 0.12, 0.09, 0.026);
    s.box(cream, 0.02, 0.32, 0.14, 0.2, 0.14, 0.02);
  },
  thread(s) {
    s.tube(wood, 0, 0.05, 0, 0.22, 0.22, 0.09, 16);
    s.tube(red, 0, 0.3, 0, 0.17, 0.17, 0.42, 16);
    s.tube(wood, 0, 0.55, 0, 0.22, 0.22, 0.09, 16);
    for (let j = 0; j < 4; j++) s.ring(pink, 0, 0.17 + j * 0.09, 0, 0.17, 0.17, 0.012, Math.PI / 2);
    s.rod(red, [0.16, 0.14, 0.05], [0.5, 0.02, 0.22], 0.014, 4);
  },
  token(s) {
    for (let j = 0; j < 3; j++) s.tube(gold, 0, 0.04 + j * 0.075, 0, 0.27, 0.27, 0.06, 20);
    s.oval(gold, 0.05, 0.5, 0, 0.24, 0.24, 0.045);
    s.ring(0xd98c12, 0.05, 0.5, 0.02, 0.2, 0.2, 0.022);
    s.box(0xd98c12, 0.05, 0.5, 0.045, 0.045, 0.2, 0.02);
  },
  tools(s) {
    s.round(red, 0, 0.18, 0, 0.72, 0.34, 0.34);
    s.box(steel, 0, 0.36, 0, 0.73, 0.04, 0.35);
    s.rod(navy, [-0.2, 0.36, 0], [-0.2, 0.52, 0], 0.024);
    s.rod(navy, [0.2, 0.36, 0], [0.2, 0.52, 0], 0.024);
    s.rod(navy, [-0.2, 0.52, 0], [0.2, 0.52, 0], 0.03);
    s.rod(steel, [0.04, 0.4, 0.06], [0.26, 0.86, 0.06], 0.034);
    s.ring(steel, 0.29, 0.93, 0.06, 0.07, 0.08, 0.028);
  },
  umbrella(s) {
    s.tube(blue, 0, 0.6, 0, 0.2, 0.047, 0.88);
    s.rod(wood, [0, 0, 0], [0, 1.17, 0], 0.036);
    s.ring(wood, 0.09, 1.16, 0, 0.09, 0.127, 0.028);
    s.oval(cream, 0, 0.87, 0.17, 0.05, 0.05, 0.03);
  },
  vase(s) {
    s.tube(0xeef3ff, 0, 0.04, 0, 0.15, 0.17, 0.08, 14);
    s.oval(0xeef3ff, 0, 0.33, 0, 0.25, 0.29, 0.25);
    s.tube(0xeef3ff, 0, 0.66, 0, 0.17, 0.1, 0.2, 14);
    s.ring(blue, 0, 0.33, 0, 0.246, 0.246, 0.02, Math.PI / 2);
    for (let j = 0; j < 7; j++) {
      const t = (j * 2 * Math.PI) / 7;
      s.oval(blue, 0.24 * Math.sin(t), 0.43, 0.24 * Math.cos(t), 0.045, 0.05, 0.045);
    }
    s.ring(blue, 0, 0.76, 0, 0.165, 0.165, 0.018, Math.PI / 2);
  },
  violin(s) {
    s.round(navy, 0, 0.62, 0, 0.34, 0.5, 0.17, 0, 0, 0.12);
    s.oval(navy, 0.03, 0.34, 0, 0.23, 0.26, 0.1);
    s.oval(navy, -0.03, 0.75, 0, 0.18, 0.2, 0.1);
    s.box(navy, -0.08, 1.03, 0, 0.13, 0.32, 0.12, 0, 0, 0.12);
    for (const y of [0.42, 0.68]) s.box(gold, 0.19, y, 0.02, 0.05, 0.07, 0.12, 0, 0, 0.12);
    s.ring(gold, 0.24, 0.55, 0, 0.06, 0.09, 0.022, 0.2);
  },
};

/** What an errand without an object points at. */
function spot(s) {
  s.tube(gold, 0, 0.029, 0, 0.54, 0.54, 0.042);
  s.tube(blue, 0, 0.056, 0, 0.423, 0.423, 0.039);
  s.oval(cream, 0, 0.55, 0, 0.112, 0.112, 0.112);
  s.ring(gold, 0, 0.55, 0, 0.22, 0.22, 0.038);
}

/** The lines of a sign: as few as fit, cut between words. */
export function signLines(text, longest = 15) {
  const lines = [];
  for (const word of text.split(/\s+/)) {
    const last = lines[lines.length - 1];
    if (last && (last + ' ' + word).length <= longest) lines[lines.length - 1] = last + ' ' + word;
    else lines.push(word);
  }
  return lines;
}

/** A street sign on its post, readable from both sides. */
function board(parent, mat, text) {
  const s = new Shapes(mat),
    lines = signLines(sign(text));
  const w = 1.62,
    h = 0.34 + 0.27 * lines.length,
    y = 1.2 + h / 2;
  s.rod(steel, [0, 0, 0], [0, y + h / 2 + 0.05, 0], 0.045);
  s.tube(navy, 0, 0.03, 0, 0.2, 0.24, 0.06, 14);
  s.round(cream, 0, y, 0, w + 0.1, h + 0.1, 0.09);
  s.create(parent, false);
  const map = canvasMap(1024, Math.round((1024 * h) / w), (c, W, H) => {
    c.fillStyle = '#1f4fa3';
    c.fillRect(0, 0, W, H);
    c.strokeStyle = c.fillStyle = '#ffffff';
    c.lineWidth = 14;
    c.strokeRect(22, 22, W - 44, H - 44);
    c.textAlign = 'center';
    c.textBaseline = 'middle';
    const row = (H - 84) / lines.length;
    c.font = 'bold ' + Math.min(150, row * 0.86) + 'px Arial';
    lines.forEach((line, i) => c.fillText(line, W / 2, 42 + row * (i + 0.54), W - 96));
  });
  for (const back of [0, Math.PI]) {
    const face = new Mesh(new PlaneGeometry(w, h), new MeshBasicMaterial({ map }));
    face.position.set(0, y, back ? -0.052 : 0.052);
    face.rotation.y = back;
    parent.add(face);
  }
}

/** What stands where an errand sends the player: a sign to read, the object
 *  it is about, or a plain marker. */
export function buildThing(parent, mat, item, text) {
  const thing = new Group();
  parent.add(thing);
  if (text) {
    board(thing, mat, text);
    return thing;
  }
  const s = new Shapes(mat);
  (things[item] ?? spot)(s);
  s.create(thing, false);
  return thing;
}

export function clearThing(thing) {
  thing.traverse((o) => {
    o.geometry?.dispose();
    if (o.material?.map) {
      o.material.map.dispose();
      o.material.dispose();
    }
  });
  thing.removeFromParent();
}
