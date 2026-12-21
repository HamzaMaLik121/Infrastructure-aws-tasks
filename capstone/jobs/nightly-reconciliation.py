#!/usr/bin/env python3
"""Restartable demo reconciliation job with atomic checkpointing."""
import argparse, json, os, tempfile, time

def write_checkpoint(path, completed, total):
    directory = os.path.dirname(os.path.abspath(path))
    fd, tmp = tempfile.mkstemp(prefix='.checkpoint-', dir=directory)
    try:
        with os.fdopen(fd, 'w') as f:
            json.dump({'completed': completed, 'total': total, 'updated_at': time.time()}, f)
            f.flush(); os.fsync(f.fileno())
        os.replace(tmp, path)
    finally:
        if os.path.exists(tmp): os.unlink(tmp)

def main():
    p = argparse.ArgumentParser()
    p.add_argument('--items', type=int, default=1000)
    p.add_argument('--batch-size', type=int, default=100)
    p.add_argument('--checkpoint', default='reconciliation-checkpoint.json')
    p.add_argument('--pause', type=float, default=0.01)
    args = p.parse_args()
    if args.items < 1 or args.batch_size < 1: raise SystemExit('items and batch-size must be positive')
    try:
        with open(args.checkpoint) as f: completed = int(json.load(f).get('completed', 0))
    except FileNotFoundError: completed = 0
    completed = min(completed, args.items)
    while completed < args.items:
        completed = min(completed + args.batch_size, args.items)
        write_checkpoint(args.checkpoint, completed, args.items)
        print(f'checkpoint={completed}/{args.items}', flush=True)
        time.sleep(args.pause)
    print(f'COMPLETE {completed}/{args.items}')
if __name__ == '__main__': main()
