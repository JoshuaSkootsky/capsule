const std = @import("std");
const types = @import("types.zig");
const actor_mod = @import("actor.zig");

pub const ActorId = types.ActorId;
pub const Message = types.Message;
pub const Actor = types.Actor;
pub const ActorProc = types.ActorProc;
pub const System = types.System;

pub const systemInit = types.System.init;
pub const systemShutdown = types.System.deinit;
pub const spawn = actor_mod.spawn;
pub const kill = actor_mod.kill;
pub const send = actor_mod.send;
pub const tryReceive = actor_mod.tryReceive;
pub const executeActorTask = actor_mod.executeActorTask;
pub const restart = actor_mod.restart;

pub const getUserState = actor_mod.getUserState;
pub const getId = actor_mod.getId;
pub const getMailbox = actor_mod.getMailbox;
