# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (C) 2026 the Bogner Chess authors
# Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.
"""Makes assets/maia/maia3-5m.onnx, the bots' network, from the published Maia 3 checkpoint.

The app feeds the bare position: ``board`` (1, 64, 12) one-hot from the mover's point of
view (the board mirrored when Black moves; channels 0-5 the mover's P N B R Q K, 6-11 the
opponent's), plus ``elo_self`` and ``elo_oppo`` (int64, shape (1,)). The wrapper below
repeats the board over the history window and appends the zero clock columns, exactly as
maia3's UCI engine does without move history, so the phone needs no model config.
Output ``logits_move`` (1, 4352): index from*64+to (a1=0 .. h8=63, mover's view), then the
256 promotions ``{file}7{file}8{q,r,b,n}``.

In an environment with maia3 (github.com/CSSLab/maia3) and its checkpoint cached:

    uv run --with onnx --with onnxruntime python tool/export_maia_onnx.py assets/maia/maia3-5m.onnx
"""

from __future__ import annotations

import sys
from types import SimpleNamespace

import chess
import numpy as np
import torch
from maia3.dataset import get_historical_tokens, tokenize_board
from maia3.model_registry import apply_model_config, resolve_checkpoint_path, resolve_model_spec
from maia3.uci import load_model


class PlainRMSNorm(torch.nn.Module):
    """torch.nn.RMSNorm in basic operations: opset 17 has no RMSNorm."""

    def __init__(self, norm: torch.nn.RMSNorm) -> None:
        super().__init__()
        self.weight, self.eps = norm.weight, norm.eps or torch.finfo(torch.float32).eps
        self.dims = tuple(range(-len(norm.normalized_shape), 0))

    def forward(self, x):
        x = x * torch.rsqrt(x.pow(2).mean(self.dims, keepdim=True) + self.eps)
        return x * self.weight if self.weight is not None else x


def plain_norms(module: torch.nn.Module) -> None:
    for name, child in module.named_children():
        if isinstance(child, torch.nn.RMSNorm):
            setattr(module, name, PlainRMSNorm(child))
        else:
            plain_norms(child)


class Bare(torch.nn.Module):
    def __init__(self, model: torch.nn.Module, history: int, extra: int) -> None:
        super().__init__()
        self.model, self.history, self.extra = model, history, extra

    def forward(self, board, elo_self, elo_oppo):
        tokens = board.repeat(1, 1, self.history)
        pad = torch.zeros(board.shape[0], 64, self.extra, dtype=board.dtype)
        logits_move, _value, _ = self.model(torch.cat([tokens, pad], dim=2), elo_self, elo_oppo)
        return logits_move


def main(out: str, model_id: str = "maia3-5m") -> None:
    spec = resolve_model_spec(model_id)
    cfg = SimpleNamespace(device="cpu", trust_checkpoint=False)
    apply_model_config(cfg, spec)
    cfg.checkpoint_path = resolve_checkpoint_path(spec, cache_dir=None, local_files_only=True)
    model = load_model(cfg).float().eval()

    board = chess.Board("r1bqkbnr/pppp1ppp/2n5/4p3/4P3/5N2/PPPP1PPP/RNBQKB1R w KQkq - 2 3")
    full = get_historical_tokens([tokenize_board(board)], cfg, 0.0, 0.0, 0.0, 0.0)
    extra = full.shape[1] - 12 * cfg.history
    with torch.no_grad():
        before = model(full.unsqueeze(0), torch.tensor([1500]), torch.tensor([1500]))[0]
    plain_norms(model)
    bare = Bare(model, cfg.history, extra).eval()

    x = tokenize_board(board).unsqueeze(0)
    elo = torch.tensor([1500], dtype=torch.long)
    with torch.no_grad():
        got = bare(x, elo, elo)
    assert torch.allclose(before, got, atol=1e-4), "wrapper differs from the model"

    torch.onnx.export(
        bare,
        (x, elo, elo),
        out,
        input_names=["board", "elo_self", "elo_oppo"],
        output_names=["logits_move"],
        opset_version=17,
        dynamo=False,
    )

    import onnxruntime as ort

    options = ort.SessionOptions()
    options.graph_optimization_level = ort.GraphOptimizationLevel.ORT_ENABLE_BASIC
    session = ort.InferenceSession(out, options)
    for fen, rating in [
        (board.fen(), 1500),
        ("8/P7/8/8/8/8/k6K/8 w - - 0 1", 900),
        ("rnbqkbnr/pp1ppppp/8/2p5/4P3/8/PPPP1PPP/RNBQKBNR w KQkq - 0 2", 2200),
    ]:
        b = chess.Board(fen)
        t = tokenize_board(b).unsqueeze(0)
        r = torch.tensor([rating], dtype=torch.long)
        with torch.no_grad():
            ref = bare(t, r, r).numpy()
        onnx_out = session.run(
            None, {"board": t.numpy(), "elo_self": r.numpy(), "elo_oppo": r.numpy()}
        )[0]
        print(fen, "max diff", float(np.abs(ref - onnx_out).max()), "top", int(onnx_out.argmax()))
    print("history", cfg.history, "extra", extra)


if __name__ == "__main__":
    main(*sys.argv[1:])
