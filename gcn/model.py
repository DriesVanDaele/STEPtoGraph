"""GCN graph classifier for STEP entity graphs, in plain PyTorch.

Follows Mandelli & Berretti, "CAD 3D Model classification by Graph Neural
Networks: A new approach based on STEP format" (arXiv:2210.16815), Sec. 3.2
and 4.2:

    3 x GCN layer (64, 32, 32), ReLU + dropout after each
    attention pooling   c = tanh(mean_n(u_n W)),  h = sum_n sigmoid(u_n . c) u_n
    FC 32 + ReLU (the "bottleneck"), FC num_classes

No PyTorch Geometric needed: graphs in a batch are stacked into one big
block-diagonal graph, and a `batch` vector maps every node to its graph.
"""

import torch
import torch.nn as nn
import torch.nn.functional as F


def gcn_norm(edge_index, num_nodes):
    """Add self loops and return (src, dst, weight) for D^-1/2 (A+I) D^-1/2.

    `edge_index` must already contain both directions of every edge.
    """
    loops = torch.arange(num_nodes, device=edge_index.device)
    src = torch.cat([edge_index[0], loops])
    dst = torch.cat([edge_index[1], loops])
    deg = torch.zeros(num_nodes, device=edge_index.device).index_add_(
        0, dst, torch.ones_like(dst, dtype=torch.float))
    inv_sqrt = deg.pow(-0.5)
    return src, dst, inv_sqrt[src] * inv_sqrt[dst]


class GCNConv(nn.Module):
    """Kipf & Welling graph convolution: H' = D^-1/2 (A+I) D^-1/2 H W + b."""

    def __init__(self, in_dim, out_dim):
        super().__init__()
        self.lin = nn.Linear(in_dim, out_dim, bias=False)
        self.bias = nn.Parameter(torch.zeros(out_dim))
        nn.init.xavier_uniform_(self.lin.weight)

    def forward(self, x, norm):
        src, dst, w = norm
        h = self.lin(x)
        out = torch.zeros_like(h).index_add_(0, dst, h[src] * w.unsqueeze(1))
        return out + self.bias


class AttentionPooling(nn.Module):
    """Graph readout of eq. (2): attention weights from a global context."""

    def __init__(self, dim):
        super().__init__()
        self.weight = nn.Parameter(torch.empty(dim, dim))
        nn.init.xavier_uniform_(self.weight)

    def forward(self, u, batch, num_graphs):
        dim = u.size(1)
        counts = torch.zeros(num_graphs, device=u.device).index_add_(
            0, batch, torch.ones_like(batch, dtype=torch.float))
        mean = torch.zeros(num_graphs, dim, device=u.device).index_add_(
            0, batch, u @ self.weight) / counts.clamp(min=1).unsqueeze(1)   # empty graph -> 0
        context = torch.tanh(mean)                                  # (G, D)
        scores = torch.sigmoid((u * context[batch]).sum(1, keepdim=True))
        return torch.zeros(num_graphs, dim, device=u.device).index_add_(
            0, batch, scores * u)                                   # (G, D)


class StepGCN(nn.Module):
    def __init__(self, in_dim, num_classes, hidden=(64, 32, 32),
                 bottleneck=32, dropout=0.5):
        super().__init__()
        dims = (in_dim,) + tuple(hidden)
        self.convs = nn.ModuleList(GCNConv(a, b) for a, b in zip(dims, dims[1:]))
        self.pool = AttentionPooling(dims[-1])
        self.fc1 = nn.Linear(dims[-1], bottleneck)
        self.fc2 = nn.Linear(bottleneck, num_classes)
        self.dropout = dropout

    def embed(self, x, edge_index, batch, num_graphs):
        """Graph embedding after attention pooling (used for retrieval)."""
        norm = gcn_norm(edge_index, x.size(0))
        for conv in self.convs:
            x = F.dropout(F.relu(conv(x, norm)), self.dropout, self.training)
        return self.pool(x, batch, num_graphs)

    def forward(self, x, edge_index, batch, num_graphs):
        h = self.embed(x, edge_index, batch, num_graphs)
        return self.fc2(F.relu(self.fc1(h)))                       # logits
