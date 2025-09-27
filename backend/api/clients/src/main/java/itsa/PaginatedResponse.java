package itsa;

import java.util.List;

public class PaginatedResponse<T> {
    private List<T> items;
    private int total;
    private int page;
    private int size;

    public PaginatedResponse(List<T> items, int total, int page, int size) {
        this.items = items;
        this.total = total;
        this.page = page;
        this.size = size;
    }

    public List<T> getItems() {
        return items;
    }

    public int getTotal() {
        return total;
    }

    public int getPage() {
        return page;
    }

    public int getSize() {
        return size;
    }
} 
